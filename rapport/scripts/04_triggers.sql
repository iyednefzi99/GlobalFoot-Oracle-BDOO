-- ============================================================================
-- SCRIPT : Triggers PL/SQL — Intégrité métier + PK composites + Audit RGPD
-- Projet : GlobalFoot (Oracle Objet-relationnel / SQL3)
-- Réf. : Oracle Corp. (2023) Object-Relational Developer's Guide; Date (2004) Intro. to Database Systems; Booch et al. (2005) UML User Guide.
-- Organisation : Par Package, regroupés directement sous chaque table cible
-- ============================================================================

SET DEFINE OFF;
SET SERVEROUTPUT ON;

-- ============================================================================
-- SEQUENCE POUR LA TABLE D'AUDIT RGPD
-- ============================================================================

CREATE SEQUENCE seq_audit_log
    START WITH 1
    INCREMENT BY 1
    NOCACHE
    NOCYCLE;

-- ============================================================================
-- PACKAGE 1 : GOUVERNANCE & INSTITUTIONS
-- ============================================================================

-- ----------------------------------------------------------------------------
-- Table : tab_confederation
-- ----------------------------------------------------------------------------

-- 1. Validation du code abbr, du nom et de l'année de fondation
CREATE OR REPLACE TRIGGER trg_int_tab_confederation
BEFORE INSERT OR UPDATE ON tab_confederation
FOR EACH ROW
BEGIN
    :NEW.code_abbr := UPPER(TRIM(:NEW.code_abbr));
    :NEW.nom := TRIM(:NEW.nom);

    IF NOT REGEXP_LIKE(:NEW.code_abbr, '^[A-Z]{2,15}$') THEN
        RAISE_APPLICATION_ERROR(
            -20101,
            'Règle (Confédération) : Le code abbr doit contenir 2 à 15 lettres majuscules (ex: UEFA, CAF, CONMEBOL).'
        );
    END IF;

    IF :NEW.annee_fondation > EXTRACT(YEAR FROM SYSDATE) THEN
        RAISE_APPLICATION_ERROR(
            -21001,
            'Règle (Confédération) : L''année de fondation ne peut pas être dans le futur.'
        );
    END IF;
END;
/

-- 2. Anti-suppression sur tab_confederation
CREATE OR REPLACE TRIGGER trg_del_tab_confederation
BEFORE DELETE ON tab_confederation
FOR EACH ROW
DECLARE
    v_count NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_count
    FROM tab_association_nationale a
    WHERE DEREF(a.confederation_ref).confed_id = :OLD.confed_id;

    IF v_count > 0 THEN
        RAISE_APPLICATION_ERROR(
            -20112,
            'Intégrité Référentielle (Delete) : Impossible de supprimer la confédération car ' || v_count ||
            ' association(s) nationale(s) y sont rattachée(s).'
        );
    END IF;
END;
/

-- ----------------------------------------------------------------------------
-- Table : tab_association_nationale
-- ----------------------------------------------------------------------------

-- 3. Validation code FIFA, REF confédération et cohérence des années
CREATE OR REPLACE TRIGGER trg_int_tab_association_nationale
BEFORE INSERT OR UPDATE ON tab_association_nationale
FOR EACH ROW
DECLARE
    v_confed Confederation_t;
BEGIN
    :NEW.code_fifa := UPPER(TRIM(:NEW.code_fifa));
    :NEW.nom := TRIM(:NEW.nom);

    IF NOT REGEXP_LIKE(:NEW.code_fifa, '^[A-Z]{3}$') THEN
        RAISE_APPLICATION_ERROR(
            -20102,
            'Règle (Association Nationale) : Le code FIFA doit comporter exactement 3 lettres majuscules (ex: FRA, BRA, SEN).'
        );
    END IF;

    IF :NEW.confederation_ref IS NOT NULL THEN
        SELECT DEREF(:NEW.confederation_ref) INTO v_confed FROM DUAL;
        IF v_confed IS NULL THEN
            RAISE_APPLICATION_ERROR(
                -20103,
                'Intégrité REF (Association Nationale) : La confédération référencée est introuvable.'
            );
        END IF;
    END IF;

    IF :NEW.annee_affiliation_fifa > EXTRACT(YEAR FROM SYSDATE) THEN
        RAISE_APPLICATION_ERROR(
            -21002,
            'Règle (Association Nationale) : L''année d''affiliation FIFA ne peut pas être dans le futur.'
        );
    END IF;

    IF :NEW.annee_affiliation_fifa < :NEW.annee_fondation THEN
        RAISE_APPLICATION_ERROR(
            -21003,
            'Règle (Association Nationale) : L''année d''affiliation FIFA doit être postérieure à la fondation de la fédération.'
        );
    END IF;
END;
/

-- 4. Anti-suppression sur tab_association_nationale (villes et équipes rattachées)
CREATE OR REPLACE TRIGGER trg_del_tab_association_nationale
BEFORE DELETE ON tab_association_nationale
FOR EACH ROW
DECLARE
    v_count NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_count
    FROM tab_ville v
    WHERE DEREF(v.pays_ref).assoc_id = :OLD.assoc_id;

    IF v_count > 0 THEN
        RAISE_APPLICATION_ERROR(
            -20911,
            'Intégrité Référentielle (Delete) : Impossible de supprimer l''association nationale car ' || v_count ||
            ' ville(s) y sont rattachée(s).'
        );
    END IF;

    SELECT COUNT(*) INTO v_count
    FROM tab_equipe e
    WHERE DEREF(e.pays_ref).assoc_id = :OLD.assoc_id;

    IF v_count > 0 THEN
        RAISE_APPLICATION_ERROR(
            -20912,
            'Intégrité Référentielle (Delete) : Impossible de supprimer l''association nationale car ' || v_count ||
            ' équipe(s) y sont rattachée(s).'
        );
    END IF;
END;
/

-- ----------------------------------------------------------------------------
-- Table : tab_ville
-- ----------------------------------------------------------------------------

-- 5. Validation code postal et REF pays
CREATE OR REPLACE TRIGGER trg_int_tab_ville
BEFORE INSERT OR UPDATE ON tab_ville
FOR EACH ROW
DECLARE
    v_pays AssociationNationale_t;
BEGIN
    :NEW.nom := TRIM(:NEW.nom);
    :NEW.code_postal := TRIM(:NEW.code_postal);

    IF :NEW.pays_ref IS NOT NULL THEN
        SELECT DEREF(:NEW.pays_ref) INTO v_pays FROM DUAL;
        IF v_pays IS NULL THEN
            RAISE_APPLICATION_ERROR(
                -20104,
                'Intégrité REF (Ville) : Le pays référencé est introuvable.'
            );
        END IF;
    END IF;
END;
/

-- ----------------------------------------------------------------------------
-- Table : tab_ligue
-- ----------------------------------------------------------------------------

-- 6. Validation division, REF association nationale et unicité saison active
CREATE OR REPLACE TRIGGER trg_int_tab_ligue
BEFORE INSERT OR UPDATE ON tab_ligue
FOR EACH ROW
DECLARE
    PRAGMA AUTONOMOUS_TRANSACTION;
    v_pays  AssociationNationale_t;
    v_count NUMBER;
BEGIN
    :NEW.code_division := UPPER(TRIM(:NEW.code_division));
    :NEW.nom_ligue := TRIM(:NEW.nom_ligue);

    IF :NEW.niveau < 1 THEN
        RAISE_APPLICATION_ERROR(
            -20105,
            'Règle (Ligue) : Le niveau hiérarchique doit être >= 1.'
        );
    END IF;

    IF :NEW.association_ref IS NOT NULL THEN
        SELECT DEREF(:NEW.association_ref) INTO v_pays FROM DUAL;
        IF v_pays IS NULL THEN
            RAISE_APPLICATION_ERROR(
                -20106,
                'Intégrité REF (Ligue) : L''association nationale référencée est introuvable.'
            );
        END IF;

        IF :NEW.est_actif = 1 AND :NEW.saison_active IS NOT NULL THEN
            SELECT COUNT(*) INTO v_count
            FROM tab_ligue l
            WHERE DEREF(l.association_ref).assoc_id = v_pays.assoc_id
              AND l.code_division = :NEW.code_division
              AND l.ligue_id != :NEW.ligue_id
              AND l.saison_active = :NEW.saison_active
              AND l.est_actif = 1;

            IF v_count > 0 THEN
                RAISE_APPLICATION_ERROR(
                    -21004,
                    'Règle (Ligue) : Une saison active identique existe déjà pour cette division et association.'
                );
            END IF;
        END IF;
    END IF;
    COMMIT;
END;
/

-- ----------------------------------------------------------------------------
-- Table : tab_commission_discipline
-- ----------------------------------------------------------------------------

-- 7. Validation nombre de membres
CREATE OR REPLACE TRIGGER trg_int_tab_commission_discipline
BEFORE INSERT OR UPDATE ON tab_commission_discipline
FOR EACH ROW
BEGIN
    :NEW.nom := TRIM(:NEW.nom);

    IF :NEW.nb_membres < 1 OR :NEW.nb_membres > 50 THEN
        RAISE_APPLICATION_ERROR(
            -20107,
            'Règle (Commission Discipline) : Le nombre de membres doit être compris entre 1 et 50.'
        );
    END IF;
END;
/

-- ----------------------------------------------------------------------------
-- Table : tab_commission_arbitrage
-- ----------------------------------------------------------------------------

-- 8. Validation nombre d'arbitres enregistrés
CREATE OR REPLACE TRIGGER trg_int_tab_commission_arbitrage
BEFORE INSERT OR UPDATE ON tab_commission_arbitrage
FOR EACH ROW
BEGIN
    :NEW.nom := TRIM(:NEW.nom);

    IF :NEW.nb_arbitres_enregistres < 1 THEN
        RAISE_APPLICATION_ERROR(
            -20108,
            'Règle (Commission Arbitrage) : Le nombre d''arbitres enregistrés doit être >= 1.'
        );
    END IF;
END;
/

-- ----------------------------------------------------------------------------
-- Table : tab_organe_antidopage
-- ----------------------------------------------------------------------------

-- 9. Validation nombre de contrôles annuels
CREATE OR REPLACE TRIGGER trg_int_tab_organe_antidopage
BEFORE INSERT OR UPDATE ON tab_organe_antidopage
FOR EACH ROW
BEGIN
    :NEW.nom := TRIM(:NEW.nom);

    IF :NEW.nb_controles_annee < 0 THEN
        RAISE_APPLICATION_ERROR(
            -20109,
            'Règle (Organe Antidopage) : Le nombre de contrôles par an ne peut pas être négatif.'
        );
    END IF;
END;
/

-- ----------------------------------------------------------------------------
-- Table : tab_ligue_continentale
-- ----------------------------------------------------------------------------

-- 10. Validation prime vainqueur et REF confédération
CREATE OR REPLACE TRIGGER trg_int_tab_ligue_continentale
BEFORE INSERT OR UPDATE ON tab_ligue_continentale
FOR EACH ROW
DECLARE
    v_confed Confederation_t;
BEGIN
    :NEW.nom_ligue_continentale := TRIM(:NEW.nom_ligue_continentale);

    IF :NEW.prime_vainqueur < 0 THEN
        RAISE_APPLICATION_ERROR(
            -20110,
            'Règle (Ligue Continentale) : La prime du vainqueur ne peut pas être négative.'
        );
    END IF;

    IF :NEW.confederation_ref IS NOT NULL THEN
        SELECT DEREF(:NEW.confederation_ref) INTO v_confed FROM DUAL;
        IF v_confed IS NULL THEN
            RAISE_APPLICATION_ERROR(
                -20111,
                'Intégrité REF (Ligue Continentale) : La confédération référencée est introuvable.'
            );
        END IF;
    END IF;
END;
/

-- ============================================================================
-- PACKAGE 2 : INFRASTRUCTURES & EQUIPEMENTS
-- ============================================================================

-- ----------------------------------------------------------------------------
-- Table : tab_stade
-- ----------------------------------------------------------------------------

-- 11. Validation capacité, pelouse, REF ville/club, unicité stade domicile et norme D1
CREATE OR REPLACE TRIGGER trg_int_tab_stade
BEFORE INSERT OR UPDATE ON tab_stade
FOR EACH ROW
DECLARE
    PRAGMA AUTONOMOUS_TRANSACTION;
    v_ville Ville_t;
    v_club  Club_t;
    v_comp  Competition_t;
    v_champ Championnat_t;
    v_count NUMBER;
BEGIN
    :NEW.nom := TRIM(:NEW.nom);
    :NEW.type_pelouse := UPPER(TRIM(:NEW.type_pelouse));

    IF :NEW.capacite IS NULL OR :NEW.capacite < 500 THEN
        RAISE_APPLICATION_ERROR(
            -20201,
            'Règle (Stade) : La capacité doit être d''au moins 500 places.'
        );
    END IF;

    IF :NEW.type_pelouse NOT IN ('GAZON_NATUREL', 'HYBRIDE', 'SYNTHETIQUE') THEN
        RAISE_APPLICATION_ERROR(
            -20202,
            'Règle (Stade) : Type de pelouse invalide (GAZON_NATUREL, HYBRIDE, SYNTHETIQUE).'
        );
    END IF;

    IF :NEW.ville_ref IS NOT NULL THEN
        SELECT DEREF(:NEW.ville_ref) INTO v_ville FROM DUAL;
        IF v_ville IS NULL THEN
            RAISE_APPLICATION_ERROR(
                -20203,
                'Intégrité REF (Stade) : La ville référencée est introuvable.'
            );
        END IF;
    END IF;

    IF :NEW.club_domicile_ref IS NOT NULL THEN
        SELECT DEREF(:NEW.club_domicile_ref) INTO v_club FROM DUAL;
        IF v_club IS NULL THEN
            RAISE_APPLICATION_ERROR(
                -20204,
                'Intégrité REF (Stade) : Le club domicile référencé est introuvable.'
            );
        END IF;

        -- Unicité du stade domicile pour un club
        SELECT COUNT(*) INTO v_count
        FROM tab_stade s
        WHERE DEREF(s.club_domicile_ref).equipe_id = v_club.equipe_id
          AND s.installation_id != :NEW.installation_id;

        IF v_count > 0 THEN
            RAISE_APPLICATION_ERROR(
                -21005,
                'Règle (Stade) : Ce club possède déjà un stade domicile attribué.'
            );
        END IF;

        -- Capacité minimale de 10 000 places si le club évolue en D1 (niveau 1)
        IF v_club.ligue_ref IS NOT NULL THEN
            SELECT DEREF(v_club.ligue_ref) INTO v_comp FROM DUAL;
            IF v_comp IS OF (Championnat_t) THEN
                v_champ := TREAT(v_comp AS Championnat_t);
                IF v_champ.niveau = 1 AND :NEW.capacite < 10000 THEN
                    RAISE_APPLICATION_ERROR(
                        -21006,
                        'Règle (Stade D1) : Un stade de club de première division doit avoir au moins 10 000 places.'
                    );
                END IF;
            END IF;
        END IF;
    END IF;
    COMMIT;
END;
/

-- ----------------------------------------------------------------------------
-- Table : tab_centre_entrainement
-- ----------------------------------------------------------------------------

-- 12. Validation terrains, REF club et unicité du centre principal par club
CREATE OR REPLACE TRIGGER trg_int_tab_centre_entrainement
BEFORE INSERT OR UPDATE ON tab_centre_entrainement
FOR EACH ROW
DECLARE
    PRAGMA AUTONOMOUS_TRANSACTION;
    v_club  Club_t;
    v_count NUMBER;
BEGIN
    :NEW.nom := TRIM(:NEW.nom);

    IF :NEW.nb_terrains < 1 THEN
        RAISE_APPLICATION_ERROR(
            -20205,
            'Règle (Centre Entraînement) : Le nombre de terrains doit être >= 1.'
        );
    END IF;

    IF :NEW.club_ref IS NOT NULL THEN
        SELECT DEREF(:NEW.club_ref) INTO v_club FROM DUAL;
        IF v_club IS NULL THEN
            RAISE_APPLICATION_ERROR(
                -20206,
                'Intégrité REF (Centre Entraînement) : Le club référencé est introuvable.'
            );
        END IF;

        SELECT COUNT(*) INTO v_count
        FROM tab_centre_entrainement c
        WHERE DEREF(c.club_ref).equipe_id = v_club.equipe_id
          AND c.installation_id != :NEW.installation_id;

        IF v_count > 0 THEN
            RAISE_APPLICATION_ERROR(
                -21007,
                'Règle (Centre Entraînement) : Ce club possède déjà un centre d''entraînement principal.'
            );
        END IF;
    END IF;
    COMMIT;
END;
/

-- ----------------------------------------------------------------------------
-- Table : tab_academie_jeunesse
-- ----------------------------------------------------------------------------

-- 13. Validation capacité d'hébergement
CREATE OR REPLACE TRIGGER trg_int_tab_academie_jeunesse
BEFORE INSERT OR UPDATE ON tab_academie_jeunesse
FOR EACH ROW
BEGIN
    :NEW.nom := TRIM(:NEW.nom);

    IF :NEW.capacite_hebergement < 1 THEN
        RAISE_APPLICATION_ERROR(
            -20207,
            'Règle (Académie Jeunesse) : La capacité d''hébergement doit être >= 1.'
        );
    END IF;
END;
/

-- ----------------------------------------------------------------------------
-- Table : tab_salle_reeducation
-- ----------------------------------------------------------------------------

-- 14. Validation capacité quotidienne et unicité de la salle active par club
CREATE OR REPLACE TRIGGER trg_int_tab_salle_reeducation
BEFORE INSERT OR UPDATE ON tab_salle_reeducation
FOR EACH ROW
DECLARE
    PRAGMA AUTONOMOUS_TRANSACTION;
    v_count NUMBER;
BEGIN
    :NEW.nom := TRIM(:NEW.nom);

    IF :NEW.capacite_quotidienne < 1 THEN
        RAISE_APPLICATION_ERROR(
            -20208,
            'Règle (Salle Rééducation) : La capacité quotidienne doit être >= 1.'
        );
    END IF;

    IF :NEW.club_ref IS NOT NULL AND :NEW.est_actif = 1 THEN
        SELECT COUNT(*) INTO v_count
        FROM tab_salle_reeducation s
        WHERE DEREF(s.club_ref).equipe_id = DEREF(:NEW.club_ref).equipe_id
          AND s.installation_id != :NEW.installation_id
          AND s.est_actif = 1;

        IF v_count > 0 THEN
            RAISE_APPLICATION_ERROR(
                -21008,
                'Règle (Salle Rééducation) : Ce club possède déjà une salle de rééducation active.'
            );
        END IF;
    END IF;
    COMMIT;
END;
/

-- ----------------------------------------------------------------------------
-- Table : tab_boutique_officielle
-- ----------------------------------------------------------------------------

-- 15. Validation CA annuel et unicité de la boutique principale par club
CREATE OR REPLACE TRIGGER trg_int_tab_boutique_officielle
BEFORE INSERT OR UPDATE ON tab_boutique_officielle
FOR EACH ROW
DECLARE
    PRAGMA AUTONOMOUS_TRANSACTION;
    v_count NUMBER;
BEGIN
    :NEW.nom := TRIM(:NEW.nom);

    IF :NEW.ca_annuel < 0 THEN
        RAISE_APPLICATION_ERROR(
            -20209,
            'Règle (Boutique Officielle) : Le CA annuel ne peut pas être négatif.'
        );
    END IF;

    IF :NEW.club_ref IS NOT NULL THEN
        SELECT COUNT(*) INTO v_count
        FROM tab_boutique_officielle b
        WHERE DEREF(b.club_ref).equipe_id = DEREF(:NEW.club_ref).equipe_id
          AND b.installation_id != :NEW.installation_id;

        IF v_count > 0 THEN
            RAISE_APPLICATION_ERROR(
                -21009,
                'Règle (Boutique Officielle) : Ce club possède déjà une boutique officielle.'
            );
        END IF;
    END IF;
    COMMIT;
END;
/

-- ----------------------------------------------------------------------------
-- Table : tab_musee_club
-- ----------------------------------------------------------------------------

-- 16. Validation prix, trophées et unicité du musée par club
CREATE OR REPLACE TRIGGER trg_int_tab_musee_club
BEFORE INSERT OR UPDATE ON tab_musee_club
FOR EACH ROW
DECLARE
    PRAGMA AUTONOMOUS_TRANSACTION;
    v_count NUMBER;
BEGIN
    :NEW.nom := TRIM(:NEW.nom);

    IF :NEW.prix_entree < 0 THEN
        RAISE_APPLICATION_ERROR(
            -20210,
            'Règle (Musée Club) : Le prix d''entrée ne peut pas être négatif.'
        );
    END IF;

    IF :NEW.nb_trophees_exposes < 0 THEN
        RAISE_APPLICATION_ERROR(
            -20211,
            'Règle (Musée Club) : Le nombre de trophées ne peut pas être négatif.'
        );
    END IF;

    IF :NEW.club_ref IS NOT NULL THEN
        SELECT COUNT(*) INTO v_count
        FROM tab_musee_club m
        WHERE DEREF(m.club_ref).equipe_id = DEREF(:NEW.club_ref).equipe_id
          AND m.installation_id != :NEW.installation_id;

        IF v_count > 0 THEN
            RAISE_APPLICATION_ERROR(
                -21010,
                'Règle (Musée Club) : Ce club possède déjà un musée.'
            );
        END IF;
    END IF;
    COMMIT;
END;
/

-- ----------------------------------------------------------------------------
-- Table : tab_zone_vip
-- ----------------------------------------------------------------------------

-- 17. Validation capacité, prix et REF stade
CREATE OR REPLACE TRIGGER trg_int_tab_zone_vip
BEFORE INSERT OR UPDATE ON tab_zone_vip
FOR EACH ROW
DECLARE
    v_stade Stade_t;
BEGIN
    :NEW.nom := TRIM(:NEW.nom);

    IF :NEW.capacite < 1 THEN
        RAISE_APPLICATION_ERROR(
            -20212,
            'Règle (Zone VIP) : La capacité doit être >= 1.'
        );
    END IF;

    IF :NEW.prix_location_match < 0 THEN
        RAISE_APPLICATION_ERROR(
            -20213,
            'Règle (Zone VIP) : Le prix de location ne peut pas être négatif.'
        );
    END IF;

    IF :NEW.stade_ref IS NOT NULL THEN
        SELECT DEREF(:NEW.stade_ref) INTO v_stade FROM DUAL;
        IF v_stade IS NULL THEN
            RAISE_APPLICATION_ERROR(
                -20214,
                'Intégrité REF (Zone VIP) : Le stade référencé est introuvable.'
            );
        END IF;
    END IF;
END;
/

-- ============================================================================
-- PACKAGE 3 : PERSONNES & METIERS
-- ============================================================================

-- ----------------------------------------------------------------------------
-- Table : tab_personne
-- ----------------------------------------------------------------------------

-- 18. Validation âge minimum (10 ans)
CREATE OR REPLACE TRIGGER trg_int_tab_personne
BEFORE INSERT OR UPDATE ON tab_personne
FOR EACH ROW
BEGIN
    :NEW.prenom := TRIM(:NEW.prenom);
    :NEW.nom := TRIM(:NEW.nom);

    IF :NEW.date_naissance IS NOT NULL THEN
        IF FLOOR(MONTHS_BETWEEN(SYSDATE, :NEW.date_naissance) / 12) < 10 THEN
            RAISE_APPLICATION_ERROR(
                -20301,
                'Règle (Personne) : L''âge doit être d''au moins 10 ans.'
            );
        END IF;
    END IF;
END;
/

-- ----------------------------------------------------------------------------
-- Table : tab_joueur
-- ----------------------------------------------------------------------------

-- 19. Validation âge (15 ans), pied préféré, taille, poids et unicité du numéro de maillot
CREATE OR REPLACE TRIGGER trg_int_tab_joueur
BEFORE INSERT OR UPDATE ON tab_joueur
FOR EACH ROW
DECLARE
    PRAGMA AUTONOMOUS_TRANSACTION;
    v_age   NUMBER;
    v_count NUMBER;
BEGIN
    :NEW.prenom := TRIM(:NEW.prenom);
    :NEW.nom := TRIM(:NEW.nom);
    :NEW.pied_prefere := UPPER(TRIM(:NEW.pied_prefere));

    IF :NEW.date_naissance IS NOT NULL THEN
        v_age := FLOOR(MONTHS_BETWEEN(SYSDATE, :NEW.date_naissance) / 12);
        IF v_age < 15 THEN
            RAISE_APPLICATION_ERROR(
                -20302,
                'Règle (Joueur) : Un joueur doit avoir au moins 15 ans.'
            );
        END IF;
    END IF;

    IF :NEW.pied_prefere IS NOT NULL AND :NEW.pied_prefere NOT IN ('DROIT', 'GAUCHE', 'LES DEUX') THEN
        RAISE_APPLICATION_ERROR(
            -20303,
            'Règle (Joueur) : Le pied préféré doit être DROIT, GAUCHE ou LES DEUX.'
        );
    END IF;

    IF :NEW.taille IS NOT NULL AND (:NEW.taille < 140 OR :NEW.taille > 230) THEN
        RAISE_APPLICATION_ERROR(
            -20304,
            'Règle (Joueur) : La taille doit être comprise entre 140 et 230 cm.'
        );
    END IF;

    IF :NEW.poids IS NOT NULL AND (:NEW.poids < 40 OR :NEW.poids > 140) THEN
        RAISE_APPLICATION_ERROR(
            -20305,
            'Règle (Joueur) : Le poids doit être compris entre 40 et 140 kg.'
        );
    END IF;

    -- Unicité du numéro de maillot au sein du même club
    IF :NEW.club_employeur_ref IS NOT NULL AND :NEW.maillot_club IS NOT NULL THEN
        SELECT COUNT(*) INTO v_count
        FROM tab_joueur j
        WHERE DEREF(j.club_employeur_ref).equipe_id = DEREF(:NEW.club_employeur_ref).equipe_id
          AND j.personne_id != :NEW.personne_id
          AND j.maillot_club = :NEW.maillot_club;

        IF v_count > 0 THEN
            RAISE_APPLICATION_ERROR(
                -21011,
                'Règle (Joueur) : Ce numéro de maillot est déjà attribué à un autre joueur de ce club.'
            );
        END IF;
    END IF;
    COMMIT;
END;
/

-- 20. Audit RGPD sur tab_joueur
CREATE OR REPLACE TRIGGER trg_audit_tab_joueur
AFTER INSERT OR UPDATE OR DELETE ON tab_joueur
FOR EACH ROW
DECLARE
    v_log AuditLog_t;
BEGIN
    v_log := AuditLog_t(
        seq_audit_log.NEXTVAL,
        'TAB_JOUEUR',
        CASE
            WHEN INSERTING THEN 'INSERT'
            WHEN UPDATING THEN 'UPDATE'
            WHEN DELETING THEN 'DELETE'
        END,
        CASE WHEN DELETING THEN 'personne_id=' || :OLD.personne_id || ', nom=' || :OLD.nom || ', prenom=' || :OLD.prenom ELSE NULL END,
        CASE WHEN INSERTING THEN 'personne_id=' || :NEW.personne_id || ', nom=' || :NEW.nom || ', prenom=' || :NEW.prenom
             WHEN UPDATING THEN 'personne_id=' || :NEW.personne_id || ', nom=' || :NEW.nom || ', prenom=' || :NEW.prenom
             ELSE NULL END,
        USER,
        SYSDATE
    );
    INSERT INTO tab_audit_log VALUES v_log;
END;
/

-- ----------------------------------------------------------------------------
-- Table : tab_entraineur
-- ----------------------------------------------------------------------------

-- 21. Validation niveau de licence d'entraînement
CREATE OR REPLACE TRIGGER trg_int_tab_entraineur
BEFORE INSERT OR UPDATE ON tab_entraineur
FOR EACH ROW
BEGIN
    :NEW.prenom := TRIM(:NEW.prenom);
    :NEW.nom := TRIM(:NEW.nom);
    :NEW.niveau_licence := UPPER(TRIM(:NEW.niveau_licence));

    IF :NEW.niveau_licence IS NOT NULL AND :NEW.niveau_licence NOT IN ('UEFA PRO', 'UEFA A', 'UEFA B', 'NATIONAL') THEN
        RAISE_APPLICATION_ERROR(
            -20306,
            'Règle (Entraîneur) : La licence doit être UEFA PRO, UEFA A, UEFA B ou NATIONAL.'
        );
    END IF;
END;
/

-- ----------------------------------------------------------------------------
-- Table : tab_arbitre
-- ----------------------------------------------------------------------------

-- 22. Validation âge minimum (18 ans), niveau et catégorie d'arbitre
CREATE OR REPLACE TRIGGER trg_int_tab_arbitre
BEFORE INSERT OR UPDATE ON tab_arbitre
FOR EACH ROW
DECLARE
    v_age NUMBER;
BEGIN
    :NEW.prenom := TRIM(:NEW.prenom);
    :NEW.nom := TRIM(:NEW.nom);
    :NEW.niveau_arbitre := UPPER(TRIM(:NEW.niveau_arbitre));
    :NEW.categorie := UPPER(TRIM(:NEW.categorie));

    IF :NEW.date_naissance IS NOT NULL THEN
        v_age := FLOOR(MONTHS_BETWEEN(SYSDATE, :NEW.date_naissance) / 12);
        IF v_age < 18 THEN
            RAISE_APPLICATION_ERROR(
                -21012,
                'Règle (Arbitre) : Un arbitre doit avoir au moins 18 ans.'
            );
        END IF;
    END IF;

    IF :NEW.niveau_arbitre IS NOT NULL AND :NEW.niveau_arbitre NOT IN ('INTERNATIONAL', 'NATIONAL', 'REGIONAL') THEN
        RAISE_APPLICATION_ERROR(
            -20307,
            'Règle (Arbitre) : Le niveau doit être INTERNATIONAL, NATIONAL ou REGIONAL.'
        );
    END IF;

    IF :NEW.categorie IS NOT NULL AND :NEW.categorie NOT IN ('CENTRAL', 'ASSISTANT', 'VAR') THEN
        RAISE_APPLICATION_ERROR(
            -20308,
            'Règle (Arbitre) : La catégorie doit être CENTRAL, ASSISTANT ou VAR.'
        );
    END IF;
END;
/

-- ----------------------------------------------------------------------------
-- Table : tab_assistant_arbitrage
-- ----------------------------------------------------------------------------

-- 23. Validation rôle d'assistant
CREATE OR REPLACE TRIGGER trg_int_tab_assistant_arbitrage
BEFORE INSERT OR UPDATE ON tab_assistant_arbitrage
FOR EACH ROW
BEGIN
    :NEW.prenom := TRIM(:NEW.prenom);
    :NEW.nom := TRIM(:NEW.nom);
    :NEW.role_assistant := UPPER(TRIM(:NEW.role_assistant));

    IF :NEW.role_assistant IS NOT NULL AND :NEW.role_assistant NOT IN ('DROIT', 'GAUCHE') THEN
        RAISE_APPLICATION_ERROR(
            -20309,
            'Règle (Assistant Arbitrage) : Le rôle doit être DROIT ou GAUCHE.'
        );
    END IF;
END;
/

-- ----------------------------------------------------------------------------
-- Table : tab_staff_medical
-- ----------------------------------------------------------------------------

-- 24. Validation salaire mensuel
CREATE OR REPLACE TRIGGER trg_int_tab_staff_medical
BEFORE INSERT OR UPDATE ON tab_staff_medical
FOR EACH ROW
BEGIN
    :NEW.prenom := TRIM(:NEW.prenom);
    :NEW.nom := TRIM(:NEW.nom);
    :NEW.specialite := UPPER(TRIM(:NEW.specialite));

    IF :NEW.salaire_mensuel < 0 THEN
        RAISE_APPLICATION_ERROR(
            -20310,
            'Règle (Staff Médical) : Le salaire mensuel ne peut pas être négatif.'
        );
    END IF;
END;
/

-- ----------------------------------------------------------------------------
-- Table : tab_recruteur
-- ----------------------------------------------------------------------------

-- 25. Validation taux de réussite
CREATE OR REPLACE TRIGGER trg_int_tab_recruteur
BEFORE INSERT OR UPDATE ON tab_recruteur
FOR EACH ROW
BEGIN
    :NEW.prenom := TRIM(:NEW.prenom);
    :NEW.nom := TRIM(:NEW.nom);

    IF :NEW.taux_reussite < 0 OR :NEW.taux_reussite > 100 THEN
        RAISE_APPLICATION_ERROR(
            -20311,
            'Règle (Recruteur) : Le taux de réussite doit être compris entre 0 et 100.'
        );
    END IF;
END;
/

-- ----------------------------------------------------------------------------
-- Table : tab_dirigeant
-- ----------------------------------------------------------------------------

-- 26. Validation fonction, dates de mandat et non-chevauchement
CREATE OR REPLACE TRIGGER trg_int_tab_dirigeant
BEFORE INSERT OR UPDATE ON tab_dirigeant
FOR EACH ROW
DECLARE
    PRAGMA AUTONOMOUS_TRANSACTION;
    v_count NUMBER;
BEGIN
    :NEW.prenom := TRIM(:NEW.prenom);
    :NEW.nom := TRIM(:NEW.nom);
    :NEW.fonction := UPPER(TRIM(:NEW.fonction));

    IF :NEW.date_fin_mandat < :NEW.date_debut_mandat THEN
        RAISE_APPLICATION_ERROR(
            -20312,
            'Règle (Dirigeant) : La date de fin de mandat doit être postérieure à la date de début.'
        );
    END IF;

    IF :NEW.club_ref IS NOT NULL THEN
        SELECT COUNT(*) INTO v_count
        FROM tab_dirigeant d
        WHERE DEREF(d.club_ref).equipe_id = DEREF(:NEW.club_ref).equipe_id
          AND d.personne_id != :NEW.personne_id
          AND d.fonction = :NEW.fonction
          AND d.date_debut_mandat <= NVL(:NEW.date_fin_mandat, DATE '9999-12-31')
          AND NVL(d.date_fin_mandat, DATE '9999-12-31') >= :NEW.date_debut_mandat;

        IF v_count > 0 THEN
            RAISE_APPLICATION_ERROR(
                -21013,
                'Règle (Dirigeant) : Un mandat chevauchant existe déjà pour cette fonction dans ce club.'
            );
        END IF;
    END IF;
    COMMIT;
END;
/

-- ============================================================================
-- PACKAGE 4 : EQUIPES & EFFECTIFS
-- ============================================================================

-- ----------------------------------------------------------------------------
-- Table : tab_equipe
-- ----------------------------------------------------------------------------

-- 27. Validation budget et classement
CREATE OR REPLACE TRIGGER trg_int_tab_equipe
BEFORE INSERT OR UPDATE ON tab_equipe
FOR EACH ROW
BEGIN
    :NEW.nom := TRIM(:NEW.nom);
    :NEW.couleurs := TRIM(:NEW.couleurs);
    :NEW.surnom := TRIM(:NEW.surnom);

    IF :NEW.budget < 0 THEN
        RAISE_APPLICATION_ERROR(
            -20401,
            'Règle (Équipe) : Le budget ne peut pas être négatif.'
        );
    END IF;

    IF :NEW.classement < 1 THEN
        RAISE_APPLICATION_ERROR(
            -20402,
            'Règle (Équipe) : Le classement doit être >= 1.'
        );
    END IF;
END;
/

-- 28. Anti-suppression sur tab_equipe (classements liés)
CREATE OR REPLACE TRIGGER trg_del_tab_equipe
BEFORE DELETE ON tab_equipe
FOR EACH ROW
DECLARE
    v_count NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_count
    FROM tab_classement c
    WHERE DEREF(c.equipe_ref).equipe_id = :OLD.equipe_id;

    IF v_count > 0 THEN
        RAISE_APPLICATION_ERROR(
            -20902,
            'Intégrité Référentielle (Delete) : Impossible de supprimer l''équipe car ' || v_count ||
            ' classement(s) y sont lié(s).'
        );
    END IF;
END;
/

-- ----------------------------------------------------------------------------
-- Table : tab_club
-- ----------------------------------------------------------------------------

-- 29. Validation division et REF stade domicile
CREATE OR REPLACE TRIGGER trg_int_tab_club
BEFORE INSERT OR UPDATE ON tab_club
FOR EACH ROW
DECLARE
    v_stade Stade_t;
BEGIN
    :NEW.nom := TRIM(:NEW.nom);
    :NEW.division_actuelle := UPPER(TRIM(:NEW.division_actuelle));

    IF :NEW.stade_domicile_ref IS NOT NULL THEN
        SELECT DEREF(:NEW.stade_domicile_ref) INTO v_stade FROM DUAL;
        IF v_stade IS NULL THEN
            RAISE_APPLICATION_ERROR(
                -20403,
                'Intégrité REF (Club) : Le stade domicile référencé est introuvable.'
            );
        END IF;
    END IF;
END;
/

-- 30. Anti-suppression sur tab_club (stades liés)
CREATE OR REPLACE TRIGGER trg_del_tab_club
BEFORE DELETE ON tab_club
FOR EACH ROW
DECLARE
    v_count NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_count
    FROM tab_stade s
    WHERE DEREF(s.club_domicile_ref).equipe_id = :OLD.equipe_id;

    IF v_count > 0 THEN
        RAISE_APPLICATION_ERROR(
            -20901,
            'Intégrité Référentielle (Delete) : Impossible de supprimer le club car ' || v_count ||
            ' stade(s) y sont lié(s) comme domicile.'
        );
    END IF;
END;
/

-- 31. Audit RGPD sur tab_club
CREATE OR REPLACE TRIGGER trg_audit_tab_club
AFTER INSERT OR UPDATE OR DELETE ON tab_club
FOR EACH ROW
DECLARE
    v_log AuditLog_t;
BEGIN
    v_log := AuditLog_t(
        seq_audit_log.NEXTVAL,
        'TAB_CLUB',
        CASE
            WHEN INSERTING THEN 'INSERT'
            WHEN UPDATING THEN 'UPDATE'
            WHEN DELETING THEN 'DELETE'
        END,
        CASE WHEN DELETING THEN 'equipe_id=' || :OLD.equipe_id || ', nom=' || :OLD.nom ELSE NULL END,
        CASE WHEN INSERTING THEN 'equipe_id=' || :NEW.equipe_id || ', nom=' || :NEW.nom
             WHEN UPDATING THEN 'equipe_id=' || :NEW.equipe_id || ', nom=' || :NEW.nom
             ELSE NULL END,
        USER,
        SYSDATE
    );
    INSERT INTO tab_audit_log VALUES v_log;
END;
/

-- ----------------------------------------------------------------------------
-- Table : tab_equipe_nationale
-- ----------------------------------------------------------------------------

-- 32. Validation code FIFA, classement, REF confédération et unicité par pays
CREATE OR REPLACE TRIGGER trg_int_tab_equipe_nationale
BEFORE INSERT OR UPDATE ON tab_equipe_nationale
FOR EACH ROW
DECLARE
    PRAGMA AUTONOMOUS_TRANSACTION;
    v_confed Confederation_t;
    v_count  NUMBER;
BEGIN
    :NEW.nom := TRIM(:NEW.nom);
    :NEW.code_fifa := UPPER(TRIM(:NEW.code_fifa));

    IF NOT REGEXP_LIKE(:NEW.code_fifa, '^[A-Z]{3}$') THEN
        RAISE_APPLICATION_ERROR(
            -20404,
            'Règle (Équipe Nationale) : Le code FIFA doit comporter exactement 3 lettres majuscules.'
        );
    END IF;

    IF :NEW.classement_fifa < 1 THEN
        RAISE_APPLICATION_ERROR(
            -20405,
            'Règle (Équipe Nationale) : Le classement FIFA doit être >= 1.'
        );
    END IF;

    IF :NEW.confederation_ref IS NOT NULL THEN
        SELECT DEREF(:NEW.confederation_ref) INTO v_confed FROM DUAL;
        IF v_confed IS NULL THEN
            RAISE_APPLICATION_ERROR(
                -20406,
                'Intégrité REF (Équipe Nationale) : La confédération référencée est introuvable.'
            );
        END IF;
    END IF;

    IF :NEW.pays_ref IS NOT NULL THEN
        SELECT COUNT(*) INTO v_count
        FROM tab_equipe_nationale e
        WHERE DEREF(e.pays_ref).assoc_id = DEREF(:NEW.pays_ref).assoc_id
          AND e.equipe_id != :NEW.equipe_id;

        IF v_count > 0 THEN
            RAISE_APPLICATION_ERROR(
                -21018,
                'Règle (Équipe Nationale) : Ce pays possède déjà une équipe nationale enregistrée.'
            );
        END IF;
    END IF;
    COMMIT;
END;
/

-- ----------------------------------------------------------------------------
-- Table : tab_poste
-- ----------------------------------------------------------------------------

-- 33. Validation code poste
CREATE OR REPLACE TRIGGER trg_int_tab_poste
BEFORE INSERT OR UPDATE ON tab_poste
FOR EACH ROW
BEGIN
    :NEW.code := UPPER(TRIM(:NEW.code));
    :NEW.libelle := TRIM(:NEW.libelle);

    IF NOT REGEXP_LIKE(:NEW.code, '^[A-Z]{2,5}$') THEN
        RAISE_APPLICATION_ERROR(
            -20407,
            'Règle (Poste) : Le code poste doit comporter 2 à 5 lettres majuscules (ex: GK, CB, ST).'
        );
    END IF;
END;
/

-- 34. Anti-suppression sur tab_poste (joueurs référencés)
CREATE OR REPLACE TRIGGER trg_del_tab_poste
BEFORE DELETE ON tab_poste
FOR EACH ROW
DECLARE
    v_count NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_count
    FROM tab_joueur j
    WHERE DEREF(j.poste_principal_ref).poste_id = :OLD.poste_id
       OR DEREF(j.poste_secondaire_ref).poste_id = :OLD.poste_id;

    IF v_count > 0 THEN
        RAISE_APPLICATION_ERROR(
            -20910,
            'Intégrité Référentielle (Delete) : Impossible de supprimer le poste car ' || v_count ||
            ' joueur(s) y sont référencé(s).'
        );
    END IF;
END;
/

-- ----------------------------------------------------------------------------
-- Table : tab_contrat_joueur
-- ----------------------------------------------------------------------------

-- 35. Trigger PK composite (joueur_ref, club_ref, date_debut)
CREATE OR REPLACE TRIGGER trg_pk_tab_contrat_joueur
BEFORE INSERT ON tab_contrat_joueur
FOR EACH ROW
BEGIN
    IF :NEW.joueur_ref IS NULL THEN
        RAISE_APPLICATION_ERROR(-21040, 'Règle Trigger PK (Contrat Joueur) : joueur_ref ne peut pas être NULL.');
    END IF;

    IF :NEW.club_ref IS NULL THEN
        RAISE_APPLICATION_ERROR(-21041, 'Règle Trigger PK (Contrat Joueur) : club_ref ne peut pas être NULL.');
    END IF;

    IF :NEW.date_debut IS NULL THEN
        RAISE_APPLICATION_ERROR(-21042, 'Règle Trigger PK (Contrat Joueur) : date_debut ne peut pas être NULL.');
    END IF;
END;
/

-- 36. Validation dates, salaire et unicité du contrat actif sur la même période
CREATE OR REPLACE TRIGGER trg_int_tab_contrat_joueur
BEFORE INSERT OR UPDATE ON tab_contrat_joueur
FOR EACH ROW
DECLARE
    PRAGMA AUTONOMOUS_TRANSACTION;
    v_count NUMBER;
BEGIN
    IF :NEW.date_fin < :NEW.date_debut THEN
        RAISE_APPLICATION_ERROR(
            -20408,
            'Règle (Contrat Joueur) : La date de fin doit être postérieure à la date de début.'
        );
    END IF;

    IF :NEW.salaire_annuel_brut < 0 THEN
        RAISE_APPLICATION_ERROR(
            -20409,
            'Règle (Contrat Joueur) : Le salaire annuel brut ne peut pas être négatif.'
        );
    END IF;

    IF :NEW.est_actif = 1 THEN
        SELECT COUNT(*) INTO v_count
        FROM tab_contrat_joueur c
        WHERE DEREF(c.joueur_ref).personne_id = DEREF(:NEW.joueur_ref).personne_id
          AND DEREF(c.club_ref).equipe_id = DEREF(:NEW.club_ref).equipe_id
          AND c.contrat_id != :NEW.contrat_id
          AND c.est_actif = 1
          AND c.date_fin >= :NEW.date_debut
          AND c.date_debut <= :NEW.date_fin;

        IF v_count > 0 THEN
            RAISE_APPLICATION_ERROR(
                -21014,
                'Règle (Contrat Joueur) : Ce joueur possède déjà un contrat actif dans ce club sur cette période.'
            );
        END IF;
    END IF;
    COMMIT;
END;
/

-- ----------------------------------------------------------------------------
-- Table : tab_transfert
-- ----------------------------------------------------------------------------

-- 37. Trigger PK composite (joueur_ref, date_transfert)
CREATE OR REPLACE TRIGGER trg_pk_tab_transfert
BEFORE INSERT ON tab_transfert
FOR EACH ROW
BEGIN
    IF :NEW.joueur_ref IS NULL THEN
        RAISE_APPLICATION_ERROR(-21043, 'Règle Trigger PK (Transfert) : joueur_ref ne peut pas être NULL.');
    END IF;

    IF :NEW.date_transfert IS NULL THEN
        RAISE_APPLICATION_ERROR(-21044, 'Règle Trigger PK (Transfert) : date_transfert ne peut pas être NULL.');
    END IF;
END;
/

-- 38. Validation indemnité, clubs différents, statut et cohérence contractuelle
CREATE OR REPLACE TRIGGER trg_int_tab_transfert
BEFORE INSERT OR UPDATE ON tab_transfert
FOR EACH ROW
DECLARE
    v_club_origine Club_t;
    v_club_dest    Club_t;
    v_date_fin     DATE;
    v_contrat_dest NUMBER;
BEGIN
    IF :NEW.indemnite_transfert < 0 THEN
        RAISE_APPLICATION_ERROR(
            -20410,
            'Règle (Transfert) : L''indemnité de transfert ne peut pas être négative.'
        );
    END IF;

    IF :NEW.club_origine_ref IS NOT NULL AND :NEW.club_destination_ref IS NOT NULL THEN
        SELECT DEREF(:NEW.club_origine_ref) INTO v_club_origine FROM DUAL;
        SELECT DEREF(:NEW.club_destination_ref) INTO v_club_dest FROM DUAL;

        IF v_club_origine.equipe_id = v_club_dest.equipe_id THEN
            RAISE_APPLICATION_ERROR(
                -20411,
                'Règle (Transfert) : Le club d''origine et de destination ne peuvent pas être identiques.'
            );
        END IF;
    END IF;

    IF :NEW.statut IS NOT NULL THEN
        :NEW.statut := UPPER(TRIM(:NEW.statut));
        IF :NEW.statut NOT IN ('EN COURS', 'TERMINE', 'ANNULE') THEN
            RAISE_APPLICATION_ERROR(
                -20412,
                'Règle (Transfert) : Le statut doit être EN COURS, TERMINE ou ANNULE.'
            );
        END IF;
    END IF;

    -- Vérification de la fin du contrat dans le club d'origine (si existant)
    IF :NEW.club_origine_ref IS NOT NULL AND :NEW.joueur_ref IS NOT NULL THEN
        BEGIN
            SELECT c.date_fin INTO v_date_fin
            FROM tab_contrat_joueur c
            WHERE DEREF(c.joueur_ref).personne_id = DEREF(:NEW.joueur_ref).personne_id
              AND DEREF(c.club_ref).equipe_id = DEREF(:NEW.club_origine_ref).equipe_id
              AND c.est_actif = 1
              AND ROWNUM = 1;

            IF v_date_fin IS NOT NULL AND :NEW.date_transfert < v_date_fin THEN
                RAISE_APPLICATION_ERROR(
                    -21015,
                    'Règle (Transfert) : La date de transfert ne peut pas être antérieure à la fin du contrat en cours.'
                );
            END IF;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN NULL;
        END;
    END IF;

    -- Vérification d'un contrat actif dans le club de destination lors de l'insertion
    IF INSERTING AND :NEW.club_destination_ref IS NOT NULL AND :NEW.joueur_ref IS NOT NULL THEN
        SELECT COUNT(*) INTO v_contrat_dest
        FROM tab_contrat_joueur c
        WHERE DEREF(c.joueur_ref).personne_id = DEREF(:NEW.joueur_ref).personne_id
          AND DEREF(c.club_ref).equipe_id = DEREF(:NEW.club_destination_ref).equipe_id
          AND c.est_actif = 1;

        IF v_contrat_dest = 0 THEN
            RAISE_APPLICATION_ERROR(
                -20420,
                'Règle (Transfert) : Le joueur doit avoir un contrat actif dans le club de destination avant un transfert.'
            );
        END IF;
    END IF;
END;
/

-- 39. Audit RGPD sur tab_transfert
CREATE OR REPLACE TRIGGER trg_audit_tab_transfert
AFTER INSERT OR UPDATE OR DELETE ON tab_transfert
FOR EACH ROW
DECLARE
    v_log AuditLog_t;
BEGIN
    v_log := AuditLog_t(
        seq_audit_log.NEXTVAL,
        'TAB_TRANSFERT',
        CASE
            WHEN INSERTING THEN 'INSERT'
            WHEN UPDATING THEN 'UPDATE'
            WHEN DELETING THEN 'DELETE'
        END,
        CASE WHEN DELETING THEN 'transfert_id=' || :OLD.transfert_id ELSE NULL END,
        CASE WHEN INSERTING THEN 'transfert_id=' || :NEW.transfert_id
             WHEN UPDATING THEN 'transfert_id=' || :NEW.transfert_id
             ELSE NULL END,
        USER,
        SYSDATE
    );
    INSERT INTO tab_audit_log VALUES v_log;
END;
/

-- ----------------------------------------------------------------------------
-- Table : tab_blessure
-- ----------------------------------------------------------------------------

-- 40. Trigger PK composite (joueur_ref, date_blessure)
CREATE OR REPLACE TRIGGER trg_pk_tab_blessure
BEFORE INSERT ON tab_blessure
FOR EACH ROW
BEGIN
    IF :NEW.joueur_ref IS NULL THEN
        RAISE_APPLICATION_ERROR(-21045, 'Règle Trigger PK (Blessure) : joueur_ref ne peut pas être NULL.');
    END IF;

    IF :NEW.date_blessure IS NULL THEN
        RAISE_APPLICATION_ERROR(-21046, 'Règle Trigger PK (Blessure) : date_blessure ne peut pas être NULL.');
    END IF;
END;
/

-- 41. Validation gravité, dates et non-chevauchement des blessures actives
CREATE OR REPLACE TRIGGER trg_int_tab_blessure
BEFORE INSERT OR UPDATE ON tab_blessure
FOR EACH ROW
DECLARE
    PRAGMA AUTONOMOUS_TRANSACTION;
    v_count NUMBER;
BEGIN
    :NEW.type_blessure := UPPER(TRIM(:NEW.type_blessure));
    :NEW.gravite := UPPER(TRIM(:NEW.gravite));

    IF :NEW.gravite NOT IN ('LÉGÈRE', 'MODÉRÉE', 'GRAVE', 'TRÈS GRAVE') THEN
        RAISE_APPLICATION_ERROR(
            -20413,
            'Règle (Blessure) : La gravité doit être LÉGÈRE, MODÉRÉE, GRAVE ou TRÈS GRAVE.'
        );
    END IF;

    IF :NEW.date_retour_prevue < :NEW.date_blessure THEN
        RAISE_APPLICATION_ERROR(
            -20414,
            'Règle (Blessure) : La date de retour prévue ne peut pas être antérieure à la date de blessure.'
        );
    END IF;

    SELECT COUNT(*) INTO v_count
    FROM tab_blessure b
    WHERE DEREF(b.joueur_ref).personne_id = DEREF(:NEW.joueur_ref).personne_id
      AND b.blessure_id != :NEW.blessure_id
      AND NVL(b.date_retour_prevue, DATE '9999-12-31') >= :NEW.date_blessure
      AND b.date_blessure <= NVL(:NEW.date_retour_prevue, DATE '9999-12-31');

    IF v_count > 0 THEN
        RAISE_APPLICATION_ERROR(
            -21016,
            'Règle (Blessure) : Ce joueur possède déjà une blessure active sur cette période.'
        );
    END IF;
    COMMIT;
END;
/

-- ----------------------------------------------------------------------------
-- Table : tab_equipe_reserve
-- ----------------------------------------------------------------------------

-- 42. Trigger PK composite (club_ref, categorie_age)
CREATE OR REPLACE TRIGGER trg_pk_tab_equipe_reserve
BEFORE INSERT ON tab_equipe_reserve
FOR EACH ROW
BEGIN
    IF :NEW.club_ref IS NULL THEN
        RAISE_APPLICATION_ERROR(-21047, 'Règle Trigger PK (Équipe Réserve) : club_ref ne peut pas être NULL.');
    END IF;

    IF :NEW.categorie_age IS NULL THEN
        RAISE_APPLICATION_ERROR(-21048, 'Règle Trigger PK (Équipe Réserve) : categorie_age ne peut pas être NULL.');
    END IF;
END;
/

-- 43. Validation catégorie âge et unicité par club
CREATE OR REPLACE TRIGGER trg_int_tab_equipe_reserve
BEFORE INSERT OR UPDATE ON tab_equipe_reserve
FOR EACH ROW
DECLARE
    PRAGMA AUTONOMOUS_TRANSACTION;
    v_count NUMBER;
BEGIN
    :NEW.categorie_age := UPPER(TRIM(:NEW.categorie_age));

    IF :NEW.categorie_age NOT IN ('U19', 'U21', 'U23', 'RESERVE') THEN
        RAISE_APPLICATION_ERROR(
            -20415,
            'Règle (Équipe Réserve) : La catégorie âge doit être U19, U21, U23 ou RESERVE.'
        );
    END IF;

    SELECT COUNT(*) INTO v_count
    FROM tab_equipe_reserve e
    WHERE DEREF(e.club_ref).equipe_id = DEREF(:NEW.club_ref).equipe_id
      AND e.equipe_reserve_id != :NEW.equipe_reserve_id
      AND e.categorie_age = :NEW.categorie_age;

    IF v_count > 0 THEN
        RAISE_APPLICATION_ERROR(
            -21017,
            'Règle (Équipe Réserve) : Ce club possède déjà une équipe réserve dans cette catégorie d''âge.'
        );
    END IF;
    COMMIT;
END;
/

-- ============================================================================
-- PACKAGE 5 : COMPETITIONS & MATCHS
-- ============================================================================

-- ----------------------------------------------------------------------------
-- Table : tab_championnat
-- ----------------------------------------------------------------------------

-- 44. Trigger PK composite (nom, saison)
CREATE OR REPLACE TRIGGER trg_pk_tab_championnat
BEFORE INSERT ON tab_championnat
FOR EACH ROW
BEGIN
    IF :NEW.nom IS NULL THEN
        RAISE_APPLICATION_ERROR(-21049, 'Règle Trigger PK (Championnat) : nom ne peut pas être NULL.');
    END IF;

    IF :NEW.saison IS NULL THEN
        RAISE_APPLICATION_ERROR(-21050, 'Règle Trigger PK (Championnat) : saison ne peut pas être NULL.');
    END IF;
END;
/

-- 45. Validation points, niveau et unicité saison active par division/fédération
CREATE OR REPLACE TRIGGER trg_int_tab_championnat
BEFORE INSERT OR UPDATE ON tab_championnat
FOR EACH ROW
DECLARE
    PRAGMA AUTONOMOUS_TRANSACTION;
    v_count NUMBER;
BEGIN
    :NEW.code_division := UPPER(TRIM(:NEW.code_division));
    :NEW.nom := TRIM(:NEW.nom);

    IF :NEW.pts_victoire < 0 OR :NEW.pts_nul < 0 OR :NEW.pts_defaite < 0 THEN
        RAISE_APPLICATION_ERROR(
            -20501,
            'Règle (Championnat) : Les points ne peuvent pas être négatifs.'
        );
    END IF;

    IF :NEW.niveau < 1 THEN
        RAISE_APPLICATION_ERROR(
            -20502,
            'Règle (Championnat) : Le niveau doit être >= 1.'
        );
    END IF;

    IF :NEW.federation_nationale_ref IS NOT NULL AND :NEW.est_active = 1 THEN
        SELECT COUNT(*) INTO v_count
        FROM tab_championnat c
        WHERE DEREF(c.federation_nationale_ref).assoc_id = DEREF(:NEW.federation_nationale_ref).assoc_id
          AND c.code_division = :NEW.code_division
          AND c.competition_id != :NEW.competition_id
          AND c.saison = :NEW.saison
          AND c.est_active = 1;

        IF v_count > 0 THEN
            RAISE_APPLICATION_ERROR(
                -21019,
                'Règle (Championnat) : Une saison active identique existe déjà pour cette division.'
            );
        END IF;
    END IF;
    COMMIT;
END;
/

-- ----------------------------------------------------------------------------
-- Table : tab_coupe
-- ----------------------------------------------------------------------------

-- 46. Trigger PK composite (nom_trophee, saison)
CREATE OR REPLACE TRIGGER trg_pk_tab_coupe
BEFORE INSERT ON tab_coupe
FOR EACH ROW
BEGIN
    IF :NEW.nom_trophee IS NULL THEN
        RAISE_APPLICATION_ERROR(-21051, 'Règle Trigger PK (Coupe) : nom_trophee ne peut pas être NULL.');
    END IF;
END;
/

-- 47. Validation nombre de tours et unicité de date de finale
CREATE OR REPLACE TRIGGER trg_int_tab_coupe
BEFORE INSERT OR UPDATE ON tab_coupe
FOR EACH ROW
DECLARE
    PRAGMA AUTONOMOUS_TRANSACTION;
    v_count NUMBER;
BEGIN
    :NEW.nom_trophee := TRIM(:NEW.nom_trophee);

    IF :NEW.nb_tours < 1 THEN
        RAISE_APPLICATION_ERROR(
            -20503,
            'Règle (Coupe) : Le nombre de tours doit être >= 1.'
        );
    END IF;

    IF :NEW.date_finale IS NOT NULL THEN
        SELECT COUNT(*) INTO v_count
        FROM tab_coupe c
        WHERE c.competition_id != :NEW.competition_id
          AND c.date_finale = :NEW.date_finale;

        IF v_count > 0 THEN
            RAISE_APPLICATION_ERROR(
                -21020,
                'Règle (Coupe) : Une autre coupe a déjà sa finale programmée à cette date.'
            );
        END IF;
    END IF;
    COMMIT;
END;
/

-- ----------------------------------------------------------------------------
-- Table : tab_type_match
-- ----------------------------------------------------------------------------

-- 48. Validation libellé
CREATE OR REPLACE TRIGGER trg_int_tab_type_match
BEFORE INSERT OR UPDATE ON tab_type_match
FOR EACH ROW
BEGIN
    :NEW.libelle := TRIM(:NEW.libelle);
END;
/

-- ----------------------------------------------------------------------------
-- Table : tab_match
-- ----------------------------------------------------------------------------

-- 49. Validation scores, équipes différentes, date compétition et disponibilité arbitre
CREATE OR REPLACE TRIGGER trg_int_tab_match
BEFORE INSERT OR UPDATE ON tab_match
FOR EACH ROW
DECLARE
    PRAGMA AUTONOMOUS_TRANSACTION;
    v_equipe_dom     Equipe_t;
    v_equipe_ext     Equipe_t;
    v_date_debut     DATE;
    v_match_conflict NUMBER;
BEGIN
    :NEW.statut := UPPER(TRIM(:NEW.statut));
    :NEW.conditions_meteo := UPPER(TRIM(:NEW.conditions_meteo));

    IF :NEW.buts_domicile IS NOT NULL AND :NEW.buts_exterieur IS NOT NULL THEN
        IF :NEW.buts_domicile < 0 OR :NEW.buts_exterieur < 0 THEN
            RAISE_APPLICATION_ERROR(
                -20504,
                'Règle (Match) : Les scores ne peuvent pas être négatifs.'
            );
        END IF;
    END IF;

    IF :NEW.equipe_domicile_ref IS NOT NULL AND :NEW.equipe_exterieur_ref IS NOT NULL THEN
        SELECT DEREF(:NEW.equipe_domicile_ref) INTO v_equipe_dom FROM DUAL;
        SELECT DEREF(:NEW.equipe_exterieur_ref) INTO v_equipe_ext FROM DUAL;

        IF v_equipe_dom.equipe_id = v_equipe_ext.equipe_id THEN
            RAISE_APPLICATION_ERROR(
                -20505,
                'Règle (Match) : Une équipe ne peut pas jouer contre elle-même.'
            );
        END IF;
    END IF;

    IF :NEW.competition_ref IS NOT NULL AND :NEW.date_match IS NOT NULL THEN
        SELECT c.date_debut INTO v_date_debut
        FROM tab_competition c
        WHERE c.competition_id = DEREF(:NEW.competition_ref).competition_id;

        IF v_date_debut IS NOT NULL AND CAST(:NEW.date_match AS DATE) < v_date_debut THEN
            RAISE_APPLICATION_ERROR(
                -21021,
                'Règle (Match) : La date du match ne peut pas être antérieure au début de la compétition.'
            );
        END IF;
    END IF;

    -- Vérification qu'un arbitre n'officie pas sur 2 matchs à moins de 4 heures d'écart
    IF :NEW.arbitre_ref IS NOT NULL AND :NEW.date_match IS NOT NULL THEN
        SELECT COUNT(*) INTO v_match_conflict
        FROM tab_match m
        WHERE DEREF(m.arbitre_ref).personne_id = DEREF(:NEW.arbitre_ref).personne_id
          AND m.match_id != :NEW.match_id
          AND ABS(EXTRACT(DAY FROM (m.date_match - :NEW.date_match)) * 24 +
                  EXTRACT(HOUR FROM (m.date_match - :NEW.date_match))) < 4;

        IF v_match_conflict > 0 THEN
            RAISE_APPLICATION_ERROR(
                -20506,
                'Règle (Match) : L''arbitre est déjà désigné sur une autre rencontre dans un créneau de moins de 4 heures.'
            );
        END IF;
    END IF;
    COMMIT;
END;
/

-- 50. Anti-suppression sur tab_match (billets liés)
CREATE OR REPLACE TRIGGER trg_del_tab_match
BEFORE DELETE ON tab_match
FOR EACH ROW
DECLARE
    v_count NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_count
    FROM tab_billet b
    WHERE DEREF(b.match_ref).match_id = :OLD.match_id;

    IF v_count > 0 THEN
        RAISE_APPLICATION_ERROR(
            -20903,
            'Intégrité Référentielle (Delete) : Impossible de supprimer le match car ' || v_count ||
            ' billet(s) y sont lié(s).'
        );
    END IF;
END;
/

-- 51. Audit RGPD sur tab_match
CREATE OR REPLACE TRIGGER trg_audit_tab_match
AFTER INSERT OR UPDATE OR DELETE ON tab_match
FOR EACH ROW
DECLARE
    v_log AuditLog_t;
BEGIN
    v_log := AuditLog_t(
        seq_audit_log.NEXTVAL,
        'TAB_MATCH',
        CASE
            WHEN INSERTING THEN 'INSERT'
            WHEN UPDATING THEN 'UPDATE'
            WHEN DELETING THEN 'DELETE'
        END,
        CASE WHEN DELETING THEN 'match_id=' || :OLD.match_id || ', statut=' || :OLD.statut ELSE NULL END,
        CASE WHEN INSERTING THEN 'match_id=' || :NEW.match_id || ', statut=' || :NEW.statut
             WHEN UPDATING THEN 'match_id=' || :NEW.match_id || ', statut=' || :NEW.statut
             ELSE NULL END,
        USER,
        SYSDATE
    );
    INSERT INTO tab_audit_log VALUES v_log;
END;
/

-- ----------------------------------------------------------------------------
-- Table : tab_match_detail
-- ----------------------------------------------------------------------------

-- 52. Validation rôle côté
CREATE OR REPLACE TRIGGER trg_int_tab_match_detail
BEFORE INSERT OR UPDATE ON tab_match_detail
FOR EACH ROW
BEGIN
    :NEW.role_cote := UPPER(TRIM(:NEW.role_cote));

    IF :NEW.role_cote NOT IN ('DOMICILE', 'EXTERIEUR') THEN
        RAISE_APPLICATION_ERROR(
            -20507,
            'Règle (Match Detail) : Le rôle côté doit être DOMICILE ou EXTERIEUR.'
        );
    END IF;
END;
/

-- ----------------------------------------------------------------------------
-- Table : tab_statistiques_match
-- ----------------------------------------------------------------------------

-- 53. Validation possession, tirs cadrés et unicité par équipe/match
CREATE OR REPLACE TRIGGER trg_int_tab_statistiques_match
BEFORE INSERT OR UPDATE ON tab_statistiques_match
FOR EACH ROW
DECLARE
    PRAGMA AUTONOMOUS_TRANSACTION;
    v_count NUMBER;
BEGIN
    IF :NEW.possession_pct < 0 OR :NEW.possession_pct > 100 THEN
        RAISE_APPLICATION_ERROR(
            -20508,
            'Règle (Statistiques Match) : Le pourcentage de possession doit être compris entre 0 et 100.'
        );
    END IF;

    IF :NEW.tirs_cadres > :NEW.tirs_totaux THEN
        RAISE_APPLICATION_ERROR(
            -20509,
            'Règle (Statistiques Match) : Les tirs cadrés ne peuvent pas dépasser le nombre total de tirs.'
        );
    END IF;

    IF :NEW.match_ref IS NOT NULL AND :NEW.equipe_ref IS NOT NULL THEN
        SELECT COUNT(*) INTO v_count
        FROM tab_statistiques_match s
        WHERE DEREF(s.match_ref).match_id = DEREF(:NEW.match_ref).match_id
          AND DEREF(s.equipe_ref).equipe_id = DEREF(:NEW.equipe_ref).equipe_id
          AND s.stat_id != :NEW.stat_id;

        IF v_count > 0 THEN
            RAISE_APPLICATION_ERROR(
                -21022,
                'Règle (Statistiques Match) : Cette équipe possède déjà des statistiques pour ce match.'
            );
        END IF;
    END IF;
    COMMIT;
END;
/

-- ----------------------------------------------------------------------------
-- Table : tab_classement
-- ----------------------------------------------------------------------------

-- 54. Cohérence arithmétique V+N+D = Joués, points = 3*V+N et unicité équipe/compétition
CREATE OR REPLACE TRIGGER trg_int_tab_classement
BEFORE INSERT OR UPDATE ON tab_classement
FOR EACH ROW
DECLARE
    PRAGMA AUTONOMOUS_TRANSACTION;
    v_count NUMBER;
BEGIN
    IF :NEW.matchs_joues != (:NEW.victoires + :NEW.nuls + :NEW.defaites) THEN
        RAISE_APPLICATION_ERROR(
            -20510,
            'Cohérence arithmétique (Classement) : Matchs joués = Victoires + Nuls + Défaites.'
        );
    END IF;

    IF :NEW.points != ((:NEW.victoires * 3) + :NEW.nuls) THEN
        RAISE_APPLICATION_ERROR(
            -20511,
            'Cohérence arithmétique (Classement) : Points = (Victoires × 3) + Nuls.'
        );
    END IF;

    IF :NEW.position < 1 THEN
        RAISE_APPLICATION_ERROR(
            -20512,
            'Règle (Classement) : La position doit être >= 1.'
        );
    END IF;

    IF :NEW.competition_ref IS NOT NULL AND :NEW.equipe_ref IS NOT NULL THEN
        SELECT COUNT(*) INTO v_count
        FROM tab_classement c
        WHERE DEREF(c.competition_ref).competition_id = DEREF(:NEW.competition_ref).competition_id
          AND DEREF(c.equipe_ref).equipe_id = DEREF(:NEW.equipe_ref).equipe_id
          AND c.classement_id != :NEW.classement_id;

        IF v_count > 0 THEN
            RAISE_APPLICATION_ERROR(
                -21023,
                'Règle (Classement) : Cette équipe possède déjà un classement dans cette compétition.'
            );
        END IF;
    END IF;
    COMMIT;
END;
/

-- ============================================================================
-- PACKAGE 6 : EVENEMENTS & STATISTIQUES
-- ============================================================================

-- ----------------------------------------------------------------------------
-- Table : tab_but
-- ----------------------------------------------------------------------------

-- 55. Validation xG, minute et appartenance du joueur à l'équipe
CREATE OR REPLACE TRIGGER trg_int_tab_but
BEFORE INSERT OR UPDATE ON tab_but
FOR EACH ROW
DECLARE
    v_count NUMBER;
BEGIN
    IF :NEW.xg_but < 0 OR :NEW.xg_but > 1 THEN
        RAISE_APPLICATION_ERROR(
            -20601,
            'Règle (But) : La valeur xG doit être comprise entre 0 et 1.'
        );
    END IF;

    IF :NEW.minute < 1 OR :NEW.minute > 120 THEN
        RAISE_APPLICATION_ERROR(
            -20602,
            'Règle (But) : La minute doit être comprise entre 1 et 120.'
        );
    END IF;

    IF :NEW.joueur_ref IS NOT NULL AND :NEW.equipe_ref IS NOT NULL THEN
        SELECT COUNT(*) INTO v_count
        FROM tab_joueur j
        WHERE j.personne_id = DEREF(:NEW.joueur_ref).personne_id
          AND (DEREF(j.club_employeur_ref).equipe_id = DEREF(:NEW.equipe_ref).equipe_id
               OR DEREF(j.selection_nationale_ref).equipe_id = DEREF(:NEW.equipe_ref).equipe_id);

        IF v_count = 0 THEN
            RAISE_APPLICATION_ERROR(
                -21024,
                'Règle (But) : Le joueur marqueur doit appartenir à l''équipe concernée.'
            );
        END IF;
    END IF;
END;
/

-- ----------------------------------------------------------------------------
-- Table : tab_carton
-- ----------------------------------------------------------------------------

-- 56. Validation type carte, suspension et participation du joueur au match
CREATE OR REPLACE TRIGGER trg_int_tab_carton
BEFORE INSERT OR UPDATE ON tab_carton
FOR EACH ROW
DECLARE
    v_count NUMBER;
BEGIN
    :NEW.type_carte := UPPER(TRIM(:NEW.type_carte));

    IF :NEW.type_carte NOT IN ('JAUNE', 'ROUGE', 'JAUNE_ROUGE') THEN
        RAISE_APPLICATION_ERROR(
            -20603,
            'Règle (Carton) : Le type de carte doit être JAUNE, ROUGE ou JAUNE_ROUGE.'
        );
    END IF;

    IF :NEW.matchs_suspension < 0 THEN
        RAISE_APPLICATION_ERROR(
            -20604,
            'Règle (Carton) : Le nombre de matchs de suspension ne peut pas être négatif.'
        );
    END IF;

    IF :NEW.joueur_ref IS NOT NULL AND :NEW.equipe_ref IS NOT NULL THEN
        SELECT COUNT(*) INTO v_count
        FROM tab_joueur j
        WHERE j.personne_id = DEREF(:NEW.joueur_ref).personne_id
          AND (DEREF(j.club_employeur_ref).equipe_id = DEREF(:NEW.equipe_ref).equipe_id
               OR DEREF(j.selection_nationale_ref).equipe_id = DEREF(:NEW.equipe_ref).equipe_id);

        IF v_count = 0 THEN
            RAISE_APPLICATION_ERROR(
                -21025,
                'Règle (Carton) : Le joueur sanctionné doit appartenir à l''équipe concernée.'
            );
        END IF;
    END IF;
END;
/

-- ----------------------------------------------------------------------------
-- Table : tab_remplacement
-- ----------------------------------------------------------------------------

-- 57. Validation type, ordre et appartenance à la même équipe
CREATE OR REPLACE TRIGGER trg_int_tab_remplacement
BEFORE INSERT OR UPDATE ON tab_remplacement
FOR EACH ROW
DECLARE
    v_entrant_club NUMBER;
    v_sortant_club NUMBER;
BEGIN
    :NEW.flag_entree_sortie := UPPER(TRIM(:NEW.flag_entree_sortie));
    :NEW.type_substitution := UPPER(TRIM(:NEW.type_substitution));

    IF :NEW.flag_entree_sortie NOT IN ('ENTREE', 'SORTIE') THEN
        RAISE_APPLICATION_ERROR(
            -20605,
            'Règle (Remplacement) : Le flag doit être ENTREE ou SORTIE.'
        );
    END IF;

    IF :NEW.type_substitution NOT IN ('TACTICAL', 'INJURY') THEN
        RAISE_APPLICATION_ERROR(
            -20606,
            'Règle (Remplacement) : Le type de substitution doit être TACTICAL ou INJURY.'
        );
    END IF;

    IF :NEW.ordre_substitution < 1 OR :NEW.ordre_substitution > 5 THEN
        RAISE_APPLICATION_ERROR(
            -20607,
            'Règle (Remplacement) : L''ordre de substitution doit être compris entre 1 et 5.'
        );
    END IF;

    IF :NEW.joueur_entrant_ref IS NOT NULL AND :NEW.joueur_sortant_ref IS NOT NULL THEN
        SELECT DEREF(j.club_employeur_ref).equipe_id INTO v_entrant_club
        FROM tab_joueur j WHERE j.personne_id = DEREF(:NEW.joueur_entrant_ref).personne_id;

        SELECT DEREF(j.club_employeur_ref).equipe_id INTO v_sortant_club
        FROM tab_joueur j WHERE j.personne_id = DEREF(:NEW.joueur_sortant_ref).personne_id;

        IF NVL(v_entrant_club, -1) != NVL(v_sortant_club, -2) THEN
            RAISE_APPLICATION_ERROR(
                -21026,
                'Règle (Remplacement) : Les joueurs entrant et sortant doivent appartenir à la même équipe.'
            );
        END IF;
    END IF;
END;
/

-- ----------------------------------------------------------------------------
-- Table : tab_tir_au_but
-- ----------------------------------------------------------------------------

-- 58. Validation numéro et round de séance
CREATE OR REPLACE TRIGGER trg_int_tab_tir_au_but
BEFORE INSERT OR UPDATE ON tab_tir_au_but
FOR EACH ROW
BEGIN
    IF :NEW.numero_tir < 1 THEN
        RAISE_APPLICATION_ERROR(
            -20608,
            'Règle (Tir au But) : Le numéro de tir doit être >= 1.'
        );
    END IF;

    IF :NEW.round_shootout < 1 THEN
        RAISE_APPLICATION_ERROR(
            -20609,
            'Règle (Tir au But) : Le round doit être >= 1.'
        );
    END IF;
END;
/

-- ----------------------------------------------------------------------------
-- Table : tab_arbitre_video
-- ----------------------------------------------------------------------------

-- 59. Validation matchs et certification VAR de l'arbitre
CREATE OR REPLACE TRIGGER trg_int_tab_arbitre_video
BEFORE INSERT OR UPDATE ON tab_arbitre_video
FOR EACH ROW
DECLARE
    v_var_certifie NUMBER;
BEGIN
    IF :NEW.matchs_variables < 0 OR :NEW.matchs_avars < 0 THEN
        RAISE_APPLICATION_ERROR(
            -20610,
            'Règle (Arbitre Vidéo) : Le nombre de matchs ne peut pas être négatif.'
        );
    END IF;

    IF :NEW.arbitre_ref IS NOT NULL THEN
        SELECT a.var_certifie INTO v_var_certifie
        FROM tab_arbitre a
        WHERE a.personne_id = DEREF(:NEW.arbitre_ref).personne_id;

        IF v_var_certifie IS NULL OR v_var_certifie != 1 THEN
            RAISE_APPLICATION_ERROR(
                -21027,
                'Règle (Arbitre Vidéo) : L''arbitre doit être certifié VAR pour officier comme arbitre vidéo.'
            );
        END IF;
    END IF;
END;
/

-- ----------------------------------------------------------------------------
-- Table : tab_action_tactique
-- ----------------------------------------------------------------------------

-- 60. Validation type action et durée positive
CREATE OR REPLACE TRIGGER trg_int_tab_action_tactique
BEFORE INSERT OR UPDATE ON tab_action_tactique
FOR EACH ROW
BEGIN
    :NEW.type_action := UPPER(TRIM(:NEW.type_action));

    IF :NEW.type_action NOT IN ('PRESSING', 'CONTRE-ATTAQUE', 'POSSESSION', 'BLOC BAS', 'TRANSITION') THEN
        RAISE_APPLICATION_ERROR(
            -20611,
            'Règle (Action Tactique) : Le type doit être PRESSING, CONTRE-ATTAQUE, POSSESSION, BLOC BAS ou TRANSITION.'
        );
    END IF;

    IF :NEW.duree IS NOT NULL AND :NEW.duree <= 0 THEN
        RAISE_APPLICATION_ERROR(
            -21028,
            'Règle (Action Tactique) : La durée doit être positive.'
        );
    END IF;
END;
/

-- ----------------------------------------------------------------------------
-- Table : tab_occasion_but
-- ----------------------------------------------------------------------------

-- 61. Validation xG et résultat
CREATE OR REPLACE TRIGGER trg_int_tab_occasion_but
BEFORE INSERT OR UPDATE ON tab_occasion_but
FOR EACH ROW
BEGIN
    IF :NEW.xg < 0 OR :NEW.xg > 1 THEN
        RAISE_APPLICATION_ERROR(
            -20612,
            'Règle (Occasion But) : La valeur xG doit être comprise entre 0 et 1.'
        );
    END IF;

    :NEW.resultat := UPPER(TRIM(:NEW.resultat));

    IF :NEW.resultat NOT IN ('BUT', 'ARRÊT DU GARDIEN', 'À CÔTÉ', 'SUR LE POTEAU') THEN
        RAISE_APPLICATION_ERROR(
            -20613,
            'Règle (Occasion But) : Le résultat doit être BUT, ARRÊT DU GARDIEN, À CÔTÉ ou SUR LE POTEAU.'
        );
    END IF;
END;
/

-- ============================================================================
-- PACKAGE 7 : PARIS SPORTIFS & FINANCE
-- ============================================================================

-- ----------------------------------------------------------------------------
-- Table : tab_bookmaker
-- ----------------------------------------------------------------------------

-- 62. Validation commission et mises min/max
CREATE OR REPLACE TRIGGER trg_int_tab_bookmaker
BEFORE INSERT OR UPDATE ON tab_bookmaker
FOR EACH ROW
BEGIN
    :NEW.nom := TRIM(:NEW.nom);
    :NEW.code_abbr := UPPER(TRIM(:NEW.code_abbr));

    IF :NEW.taux_commission < 0 OR :NEW.taux_commission > 20 THEN
        RAISE_APPLICATION_ERROR(
            -20701,
            'Règle (Bookmaker) : Le taux de commission doit être compris entre 0 et 20%.'
        );
    END IF;

    IF :NEW.mise_min < 0 OR :NEW.mise_max < 0 THEN
        RAISE_APPLICATION_ERROR(
            -20702,
            'Règle (Bookmaker) : Les mises min et max ne peuvent pas être négatives.'
        );
    END IF;

    IF :NEW.mise_min > :NEW.mise_max THEN
        RAISE_APPLICATION_ERROR(
            -20703,
            'Règle (Bookmaker) : La mise minimum ne peut pas dépasser la mise maximum.'
        );
    END IF;
END;
/

-- ----------------------------------------------------------------------------
-- Table : tab_marche_pari
-- ----------------------------------------------------------------------------

-- 63. Validation cotes min/max
CREATE OR REPLACE TRIGGER trg_int_tab_marche_pari
BEFORE INSERT OR UPDATE ON tab_marche_pari
FOR EACH ROW
BEGIN
    :NEW.code := UPPER(TRIM(:NEW.code));
    :NEW.libelle := TRIM(:NEW.libelle);

    IF :NEW.min_odd < 1.01 THEN
        RAISE_APPLICATION_ERROR(
            -20704,
            'Règle (Marché Pari) : La cote minimum doit être >= 1.01.'
        );
    END IF;

    IF :NEW.max_odd < :NEW.min_odd THEN
        RAISE_APPLICATION_ERROR(
            -20705,
            'Règle (Marché Pari) : La cote maximum doit être >= la cote minimum.'
        );
    END IF;
END;
/

-- ----------------------------------------------------------------------------
-- Table : tab_cote_match
-- ----------------------------------------------------------------------------

-- 64. Validation cote > 1.00, disponibilité et blocage après coup d'envoi
CREATE OR REPLACE TRIGGER trg_int_tab_cote_match
BEFORE INSERT OR UPDATE ON tab_cote_match
FOR EACH ROW
DECLARE
    v_date_match TIMESTAMP;
BEGIN
    IF :NEW.cote_valeur <= 1.00 THEN
        RAISE_APPLICATION_ERROR(
            -20706,
            'Règle (Cote Match) : La cote doit être strictement supérieure à 1.00.'
        );
    END IF;

    IF :NEW.cote_actuelle <= 1.00 THEN
        RAISE_APPLICATION_ERROR(
            -20707,
            'Règle (Cote Match) : La cote actuelle doit être strictement supérieure à 1.00.'
        );
    END IF;

    IF :NEW.est_disponible IS NOT NULL AND :NEW.est_disponible NOT IN (0, 1) THEN
        RAISE_APPLICATION_ERROR(
            -20708,
            'Règle (Cote Match) : La disponibilité doit être 0 ou 1.'
        );
    END IF;

    IF :NEW.match_ref IS NOT NULL AND :NEW.date_maj IS NOT NULL THEN
        SELECT m.date_match INTO v_date_match
        FROM tab_match m
        WHERE m.match_id = DEREF(:NEW.match_ref).match_id;

        IF v_date_match IS NOT NULL AND :NEW.date_maj > v_date_match THEN
            RAISE_APPLICATION_ERROR(
                -21029,
                'Règle (Cote Match) : La cote ne peut pas être modifiée après le début du match.'
            );
        END IF;
    END IF;
END;
/

-- ----------------------------------------------------------------------------
-- Table : tab_pari_combine
-- ----------------------------------------------------------------------------

-- 65. Validation mise, cote totale et minimum 2 sélections
CREATE OR REPLACE TRIGGER trg_int_tab_pari_combine
BEFORE INSERT OR UPDATE ON tab_pari_combine
FOR EACH ROW
BEGIN
    IF :NEW.mise <= 0 THEN
        RAISE_APPLICATION_ERROR(
            -20709,
            'Règle (Pari Combiné) : La mise doit être > 0.'
        );
    END IF;

    IF :NEW.cote_totale <= 1.00 THEN
        RAISE_APPLICATION_ERROR(
            -20710,
            'Règle (Pari Combiné) : La cote totale doit être > 1.00.'
        );
    END IF;

    IF :NEW.nb_selections < 2 THEN
        RAISE_APPLICATION_ERROR(
            -21030,
            'Règle (Pari Combiné) : Un pari combiné doit contenir au moins 2 sélections.'
        );
    END IF;
END;
/

-- ----------------------------------------------------------------------------
-- Table : tab_grille_pari
-- ----------------------------------------------------------------------------

-- 66. Validation prix, cagnotte et minimum 3 matchs
CREATE OR REPLACE TRIGGER trg_int_tab_grille_pari
BEFORE INSERT OR UPDATE ON tab_grille_pari
FOR EACH ROW
BEGIN
    IF :NEW.prix_participation < 0 THEN
        RAISE_APPLICATION_ERROR(
            -20711,
            'Règle (Grille Pari) : Le prix de participation ne peut pas être négatif.'
        );
    END IF;

    IF :NEW.cagnotte < 0 THEN
        RAISE_APPLICATION_ERROR(
            -20712,
            'Règle (Grille Pari) : La cagnotte ne peut pas être négative.'
        );
    END IF;

    IF :NEW.nb_matchs < 3 THEN
        RAISE_APPLICATION_ERROR(
            -21031,
            'Règle (Grille Pari) : Une grille doit contenir au moins 3 matchs.'
        );
    END IF;
END;
/

-- ----------------------------------------------------------------------------
-- Table : tab_historique_cote
-- ----------------------------------------------------------------------------

-- 67. Validation valeurs et unicité par horodatage
CREATE OR REPLACE TRIGGER trg_int_tab_historique_cote
BEFORE INSERT OR UPDATE ON tab_historique_cote
FOR EACH ROW
DECLARE
    PRAGMA AUTONOMOUS_TRANSACTION;
    v_count NUMBER;
BEGIN
    IF :NEW.valeur_anterieure <= 0 OR :NEW.valeur_nouvelle <= 0 THEN
        RAISE_APPLICATION_ERROR(
            -20713,
            'Règle (Historique Cote) : Les valeurs de cote doivent être > 0.'
        );
    END IF;

    IF :NEW.cote_ref IS NOT NULL AND :NEW.date_changement IS NOT NULL THEN
        SELECT COUNT(*) INTO v_count
        FROM tab_historique_cote h
        WHERE DEREF(h.cote_ref).cote_id = DEREF(:NEW.cote_ref).cote_id
          AND h.historique_id != :NEW.historique_id
          AND h.date_changement = :NEW.date_changement;

        IF v_count > 0 THEN
            RAISE_APPLICATION_ERROR(
                -21032,
                'Règle (Historique Cote) : Une valeur existe déjà à cette date/heure pour cette cote.'
            );
        END IF;
    END IF;
    COMMIT;
END;
/

-- ----------------------------------------------------------------------------
-- Table : tab_limite_mise
-- ----------------------------------------------------------------------------

-- 68. Validation limites et unicité par couple bookmaker/marché
CREATE OR REPLACE TRIGGER trg_int_tab_limite_mise
BEFORE INSERT OR UPDATE ON tab_limite_mise
FOR EACH ROW
DECLARE
    PRAGMA AUTONOMOUS_TRANSACTION;
    v_count NUMBER;
BEGIN
    IF :NEW.limite_min < 0 OR :NEW.limite_max < 0 THEN
        RAISE_APPLICATION_ERROR(
            -20714,
            'Règle (Limite Mise) : Les limites ne peuvent pas être négatives.'
        );
    END IF;

    IF :NEW.limite_min > :NEW.limite_max THEN
        RAISE_APPLICATION_ERROR(
            -20715,
            'Règle (Limite Mise) : La limite minimum doit être <= la limite maximum.'
        );
    END IF;

    IF :NEW.bookmaker_ref IS NOT NULL AND :NEW.marche_ref IS NOT NULL THEN
        SELECT COUNT(*) INTO v_count
        FROM tab_limite_mise l
        WHERE DEREF(l.bookmaker_ref).bookmaker_id = DEREF(:NEW.bookmaker_ref).bookmaker_id
          AND DEREF(l.marche_ref).marche_id = DEREF(:NEW.marche_ref).marche_id
          AND l.limite_id != :NEW.limite_id;

        IF v_count > 0 THEN
            RAISE_APPLICATION_ERROR(
                -21033,
                'Règle (Limite Mise) : Une limite existe déjà pour ce bookmaker sur ce marché.'
            );
        END IF;
    END IF;
    COMMIT;
END;
/

-- ----------------------------------------------------------------------------
-- Table : tab_sponsor
-- ----------------------------------------------------------------------------

-- 69. Validation budget et dates de contrat
CREATE OR REPLACE TRIGGER trg_int_tab_sponsor
BEFORE INSERT OR UPDATE ON tab_sponsor
FOR EACH ROW
BEGIN
    :NEW.nom := TRIM(:NEW.nom);
    :NEW.secteur_activite := TRIM(:NEW.secteur_activite);

    IF :NEW.budget_annuel < 0 THEN
        RAISE_APPLICATION_ERROR(
            -20716,
            'Règle (Sponsor) : Le budget annuel ne peut pas être négatif.'
        );
    END IF;

    IF :NEW.date_fin_contrat < :NEW.date_debut_contrat THEN
        RAISE_APPLICATION_ERROR(
            -20717,
            'Règle (Sponsor) : La date de fin de contrat doit être postérieure à la date de début.'
        );
    END IF;
END;
/

-- ============================================================================
-- PACKAGE 8 : BILLETTERIE & ADMINISTRATION
-- ============================================================================

-- ----------------------------------------------------------------------------
-- Table : tab_equipementier
-- ----------------------------------------------------------------------------

-- 70. Validation valeur contrat
CREATE OR REPLACE TRIGGER trg_int_tab_equipementier
BEFORE INSERT OR UPDATE ON tab_equipementier
FOR EACH ROW
BEGIN
    :NEW.nom := TRIM(:NEW.nom);

    IF :NEW.valeur_contrat < 0 THEN
        RAISE_APPLICATION_ERROR(
            -20801,
            'Règle (Équipementier) : La valeur du contrat ne peut pas être négative.'
        );
    END IF;
END;
/

-- ----------------------------------------------------------------------------
-- Table : tab_tenue
-- ----------------------------------------------------------------------------

-- 71. Trigger PK composite (club_ref, saison, type_tenue)
CREATE OR REPLACE TRIGGER trg_pk_tab_tenue
BEFORE INSERT ON tab_tenue
FOR EACH ROW
BEGIN
    IF :NEW.club_ref IS NULL THEN
        RAISE_APPLICATION_ERROR(-21052, 'Règle Trigger PK (Tenue) : club_ref ne peut pas être NULL.');
    END IF;

    IF :NEW.saison IS NULL THEN
        RAISE_APPLICATION_ERROR(-21053, 'Règle Trigger PK (Tenue) : saison ne peut pas être NULL.');
    END IF;

    IF :NEW.type_tenue IS NULL THEN
        RAISE_APPLICATION_ERROR(-21054, 'Règle Trigger PK (Tenue) : type_tenue ne peut pas être NULL.');
    END IF;
END;
/

-- 72. Validation type, prix et unicité par club/saison/type
CREATE OR REPLACE TRIGGER trg_int_tab_tenue
BEFORE INSERT OR UPDATE ON tab_tenue
FOR EACH ROW
DECLARE
    PRAGMA AUTONOMOUS_TRANSACTION;
    v_count NUMBER;
BEGIN
    :NEW.type_tenue := UPPER(TRIM(:NEW.type_tenue));

    IF :NEW.type_tenue NOT IN ('DOMICILE', 'EXTERIEUR', 'TROISIEME', 'GARDIEN') THEN
        RAISE_APPLICATION_ERROR(
            -20802,
            'Règle (Tenue) : Le type de tenue doit être DOMICILE, EXTERIEUR, TROISIEME ou GARDIEN.'
        );
    END IF;

    IF :NEW.prix_vente_public < 0 THEN
        RAISE_APPLICATION_ERROR(
            -20803,
            'Règle (Tenue) : Le prix de vente public ne peut pas être négatif.'
        );
    END IF;

    SELECT COUNT(*) INTO v_count
    FROM tab_tenue t
    WHERE DEREF(t.club_ref).equipe_id = DEREF(:NEW.club_ref).equipe_id
      AND t.tenue_id != :NEW.tenue_id
      AND t.saison = :NEW.saison
      AND t.type_tenue = :NEW.type_tenue;

    IF v_count > 0 THEN
        RAISE_APPLICATION_ERROR(
            -21034,
            'Règle (Tenue) : Ce club possède déjà une tenue de ce type pour cette saison.'
        );
    END IF;
    COMMIT;
END;
/

-- ----------------------------------------------------------------------------
-- Table : tab_billet
-- ----------------------------------------------------------------------------

-- 73. Validation prix, disponibilité et blocage vente après coup d'envoi
CREATE OR REPLACE TRIGGER trg_int_tab_billet
BEFORE INSERT OR UPDATE ON tab_billet
FOR EACH ROW
DECLARE
    v_date_match TIMESTAMP;
BEGIN
    :NEW.categorie_place := UPPER(TRIM(:NEW.categorie_place));
    :NEW.tribune := TRIM(:NEW.tribune);

    IF :NEW.prix < 0 THEN
        RAISE_APPLICATION_ERROR(
            -20804,
            'Règle (Billet) : Le prix ne peut pas être négatif.'
        );
    END IF;

    IF :NEW.est_vendu IS NOT NULL AND :NEW.est_vendu NOT IN (0, 1) THEN
        RAISE_APPLICATION_ERROR(
            -20805,
            'Règle (Billet) : La colonne est_vendu doit être 0 ou 1.'
        );
    END IF;

    IF :NEW.match_ref IS NOT NULL AND :NEW.date_achat IS NOT NULL THEN
        SELECT m.date_match INTO v_date_match
        FROM tab_match m
        WHERE m.match_id = DEREF(:NEW.match_ref).match_id;

        IF v_date_match IS NOT NULL AND :NEW.date_achat > CAST(v_date_match AS DATE) THEN
            RAISE_APPLICATION_ERROR(
                -21035,
                'Règle (Billet) : Un billet ne peut pas être acheté après le début du match.'
            );
        END IF;
    END IF;
END;
/

-- ----------------------------------------------------------------------------
-- Table : tab_abonnement
-- ----------------------------------------------------------------------------

-- 74. Trigger PK composite (supporter_ref, club_ref, date_debut)
CREATE OR REPLACE TRIGGER trg_pk_tab_abonnement
BEFORE INSERT ON tab_abonnement
FOR EACH ROW
BEGIN
    IF :NEW.supporter_ref IS NULL THEN
        RAISE_APPLICATION_ERROR(-21055, 'Règle Trigger PK (Abonnement) : supporter_ref ne peut pas être NULL.');
    END IF;

    IF :NEW.club_ref IS NULL THEN
        RAISE_APPLICATION_ERROR(-21056, 'Règle Trigger PK (Abonnement) : club_ref ne peut pas être NULL.');
    END IF;

    IF :NEW.date_debut IS NULL THEN
        RAISE_APPLICATION_ERROR(-21057, 'Règle Trigger PK (Abonnement) : date_debut ne peut pas être NULL.');
    END IF;
END;
/

-- 75. Validation dates, prix et non-chevauchement
CREATE OR REPLACE TRIGGER trg_int_tab_abonnement
BEFORE INSERT OR UPDATE ON tab_abonnement
FOR EACH ROW
DECLARE
    PRAGMA AUTONOMOUS_TRANSACTION;
    v_count NUMBER;
BEGIN
    :NEW.categorie := UPPER(TRIM(:NEW.categorie));

    IF :NEW.prix_annuel < 0 THEN
        RAISE_APPLICATION_ERROR(
            -20806,
            'Règle (Abonnement) : Le prix annuel ne peut pas être négatif.'
        );
    END IF;

    IF :NEW.date_fin < :NEW.date_debut THEN
        RAISE_APPLICATION_ERROR(
            -20807,
            'Règle (Abonnement) : La date de fin doit être postérieure à la date de début.'
        );
    END IF;

    SELECT COUNT(*) INTO v_count
    FROM tab_abonnement a
    WHERE DEREF(a.supporter_ref).personne_id = DEREF(:NEW.supporter_ref).personne_id
      AND DEREF(a.club_ref).equipe_id = DEREF(:NEW.club_ref).equipe_id
      AND a.abonnement_id != :NEW.abonnement_id
      AND a.date_debut <= :NEW.date_fin
      AND a.date_fin >= :NEW.date_debut;

    IF v_count > 0 THEN
        RAISE_APPLICATION_ERROR(
            -21036,
            'Règle (Abonnement) : Cet abonnement chevauche un abonnement existant pour ce supporter dans ce club.'
        );
    END IF;
    COMMIT;
END;
/

-- ----------------------------------------------------------------------------
-- Table : tab_service_securite
-- ----------------------------------------------------------------------------

-- 76. Validation heures de travail par match
CREATE OR REPLACE TRIGGER trg_int_tab_service_securite
BEFORE INSERT OR UPDATE ON tab_service_securite
FOR EACH ROW
BEGIN
    :NEW.qualification := UPPER(TRIM(:NEW.qualification));
    :NEW.zone_responsabilite := TRIM(:NEW.zone_responsabilite);

    IF :NEW.heures_travail < 0 OR :NEW.heures_travail > 12 THEN
        RAISE_APPLICATION_ERROR(
            -20808,
            'Règle (Service Sécurité) : Les heures de travail par match doivent être comprises entre 0 et 12.'
        );
    END IF;
END;
/

-- ----------------------------------------------------------------------------
-- Table : tab_hospitalite_vip
-- ----------------------------------------------------------------------------

-- 77. Trigger PK composite (stade_ref, nom)
CREATE OR REPLACE TRIGGER trg_pk_tab_hospitalite_vip
BEFORE INSERT ON tab_hospitalite_vip
FOR EACH ROW
BEGIN
    IF :NEW.stade_ref IS NULL THEN
        RAISE_APPLICATION_ERROR(-21058, 'Règle Trigger PK (Hospitalité VIP) : stade_ref ne peut pas être NULL.');
    END IF;

    IF :NEW.nom IS NULL THEN
        RAISE_APPLICATION_ERROR(-21059, 'Règle Trigger PK (Hospitalité VIP) : nom ne peut pas être NULL.');
    END IF;
END;
/

-- 78. Validation capacité et prix de location
CREATE OR REPLACE TRIGGER trg_int_tab_hospitalite_vip
BEFORE INSERT OR UPDATE ON tab_hospitalite_vip
FOR EACH ROW
BEGIN
    :NEW.nom := TRIM(:NEW.nom);
    :NEW.type_zone := UPPER(TRIM(:NEW.type_zone));

    IF :NEW.capacite < 1 THEN
        RAISE_APPLICATION_ERROR(
            -20809,
            'Règle (Hospitalité VIP) : La capacité doit être >= 1.'
        );
    END IF;

    IF :NEW.prix_location_match < 0 THEN
        RAISE_APPLICATION_ERROR(
            -20810,
            'Règle (Hospitalité VIP) : Le prix de location ne peut pas être négatif.'
        );
    END IF;
END;
/

-- ----------------------------------------------------------------------------
-- Table : tab_service_nutrition
-- ----------------------------------------------------------------------------

-- 79. Trigger PK composite (club_ref, specialite)
CREATE OR REPLACE TRIGGER trg_pk_tab_service_nutrition
BEFORE INSERT ON tab_service_nutrition
FOR EACH ROW
BEGIN
    IF :NEW.club_ref IS NULL THEN
        RAISE_APPLICATION_ERROR(-21060, 'Règle Trigger PK (Service Nutrition) : club_ref ne peut pas être NULL.');
    END IF;

    IF :NEW.specialite IS NULL THEN
        RAISE_APPLICATION_ERROR(-21061, 'Règle Trigger PK (Service Nutrition) : specialite ne peut pas être NULL.');
    END IF;
END;
/

-- 80. Validation consultations et unicité par spécialité dans le club
CREATE OR REPLACE TRIGGER trg_int_tab_service_nutrition
BEFORE INSERT OR UPDATE ON tab_service_nutrition
FOR EACH ROW
DECLARE
    PRAGMA AUTONOMOUS_TRANSACTION;
    v_count NUMBER;
BEGIN
    :NEW.specialite := UPPER(TRIM(:NEW.specialite));

    IF :NEW.consultations_par_semaine < 0 THEN
        RAISE_APPLICATION_ERROR(
            -20811,
            'Règle (Service Nutrition) : Le nombre de consultations par semaine ne peut pas être négatif.'
        );
    END IF;

    SELECT COUNT(*) INTO v_count
    FROM tab_service_nutrition n
    WHERE DEREF(n.club_ref).equipe_id = DEREF(:NEW.club_ref).equipe_id
      AND n.nutrition_id != :NEW.nutrition_id
      AND n.specialite = :NEW.specialite;

    IF v_count > 0 THEN
        RAISE_APPLICATION_ERROR(
            -21038,
            'Règle (Service Nutrition) : Ce club possède déjà un nutritionniste avec cette spécialité.'
        );
    END IF;
    COMMIT;
END;
/

-- ----------------------------------------------------------------------------
-- Table : tab_droits_media
-- ----------------------------------------------------------------------------

-- 81. Trigger PK composite (diffuseur, competition_ref, date_debut)
CREATE OR REPLACE TRIGGER trg_pk_tab_droits_media
BEFORE INSERT ON tab_droits_media
FOR EACH ROW
BEGIN
    IF :NEW.diffuseur IS NULL THEN
        RAISE_APPLICATION_ERROR(-21062, 'Règle Trigger PK (Droits Média) : diffuseur ne peut pas être NULL.');
    END IF;

    IF :NEW.competition_ref IS NULL THEN
        RAISE_APPLICATION_ERROR(-21063, 'Règle Trigger PK (Droits Média) : competition_ref ne peut pas être NULL.');
    END IF;

    IF :NEW.date_debut IS NULL THEN
        RAISE_APPLICATION_ERROR(-21064, 'Règle Trigger PK (Droits Média) : date_debut ne peut pas être NULL.');
    END IF;
END;
/

-- 82. Validation montant contrat et non-chevauchement par compétition
CREATE OR REPLACE TRIGGER trg_int_tab_droits_media
BEFORE INSERT OR UPDATE ON tab_droits_media
FOR EACH ROW
DECLARE
    PRAGMA AUTONOMOUS_TRANSACTION;
    v_count NUMBER;
BEGIN
    :NEW.diffuseur := TRIM(:NEW.diffuseur);

    IF :NEW.montant_contrat < 0 THEN
        RAISE_APPLICATION_ERROR(
            -20812,
            'Règle (Droits Média) : Le montant du contrat ne peut pas être négatif.'
        );
    END IF;

    SELECT COUNT(*) INTO v_count
    FROM tab_droits_media d
    WHERE DEREF(d.competition_ref).competition_id = DEREF(:NEW.competition_ref).competition_id
      AND d.media_id != :NEW.media_id
      AND d.date_debut <= :NEW.date_fin
      AND d.date_fin >= :NEW.date_debut;

    IF v_count > 0 THEN
        RAISE_APPLICATION_ERROR(
            -21039,
            'Règle (Droits Média) : Un contrat de diffusion existe déjà pour cette période sur cette compétition.'
        );
    END IF;
    COMMIT;
END;
/

-- ============================================================================
-- COMMIT FINAL
-- ============================================================================

COMMIT;

-- ============================================================================
-- FIN DU SCRIPT 04_triggers.sql
-- ============================================================================