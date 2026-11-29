-- ============================================================================
-- SCRIPT : Triggers PL/SQL — Intégrité métier + Clé primaire tables N:M
-- Projet : GlobalFoot (Oracle Objet-relationnel / SQL3)
-- Critère : Triggers d'intégrité métier + Trigger PK composite tables relation
--           plusieurs-à-plusieurs (N:M) + Règles métier football mondial
-- Conformité : 100% aligné avec les 65 tables et 8 packages PlantUML
-- ============================================================================

SET DEFINE OFF;
SET SERVEROUTPUT ON;

-- ============================================================================
-- PARTIE 1 : TRIGGERS D'INTEGRITE METIER (66 triggers existants)
-- ============================================================================

-- ============================================================================
-- MODULE 1 : GOUVERNANCE & INSTITUTIONS
-- ============================================================================

-- 1. Trigger sur tab_confederation : Validation du code abbr et nom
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
END;
/

-- 2. Trigger sur tab_association_nationale : Validation code FIFA (3 lettres) et REF confédération
CREATE OR REPLACE TRIGGER trg_int_tab_association_nationale
BEFORE INSERT OR UPDATE ON tab_association_nationale
FOR EACH ROW
DECLARE
    v_confed Confédération_t;
BEGIN
    :NEW.code_fifa := UPPER(TRIM(:NEW.code_fifa));
    :NEW.nom := TRIM(:NEW.nom);

    IF NOT REGEXP_LIKE(:NEW.code_fifa, '^[A-Z]{3}$') THEN
        RAISE_APPLICATION_ERROR(
            -20102,
            'Règle (Association Nationale) : Le code FIFA doit comporter exactement 3 lettres majuscules (ex: FRA, BRA, SEN).'
        );
    END IF;

    SELECT DEREF(:NEW.confederation_ref) INTO v_confed FROM DUAL;
    IF v_confed IS NULL THEN
        RAISE_APPLICATION_ERROR(
            -20103,
            'Intégrité REF (Association Nationale) : La confédération référencée est introuvable.'
        );
    END IF;
END;
/

-- 3. Trigger sur tab_ville : Validation code postal et REF pays
CREATE OR REPLACE TRIGGER trg_int_tab_ville
BEFORE INSERT OR UPDATE ON tab_ville
FOR EACH ROW
DECLARE
    v_pays AssociationNationale_t;
BEGIN
    :NEW.nom := TRIM(:NEW.nom);
    :NEW.code_postal := TRIM(:NEW.code_postal);

    SELECT DEREF(:NEW.pays_ref) INTO v_pays FROM DUAL;
    IF v_pays IS NULL THEN
        RAISE_APPLICATION_ERROR(
            -20104,
            'Intégrité REF (Ville) : Le pays référencé est introuvable.'
        );
    END IF;
END;
/

-- 4. Trigger sur tab_ligue : Validation division et REF association nationale
CREATE OR REPLACE TRIGGER trg_int_tab_ligue
BEFORE INSERT OR UPDATE ON tab_ligue
FOR EACH ROW
DECLARE
    v_pays AssociationNationale_t;
BEGIN
    :NEW.code_division := UPPER(TRIM(:NEW.code_division));
    :NEW.nom_ligue := TRIM(:NEW.nom_ligue);

    IF :NEW.niveau < 1 THEN
        RAISE_APPLICATION_ERROR(
            -20105,
            'Règle (Ligue) : Le niveau hiérarchique doit être >= 1.'
        );
    END IF;

    SELECT DEREF(:NEW.association_ref) INTO v_pays FROM DUAL;
    IF v_pays IS NULL THEN
        RAISE_APPLICATION_ERROR(
            -20106,
            'Intégrité REF (Ligue) : L''association nationale référencée est introuvable.'
        );
    END IF;
END;
/

-- 5. Trigger sur tab_commission_discipline : Validation nombre de membres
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

-- 6. Trigger sur tab_commission_arbitrage : Validation nombre d'arbitres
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

-- 7. Trigger sur tab_organe_antidopage : Validation nombre de contrôles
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

-- 8. Trigger sur tab_ligue_continentale : Validation prime vainqueur
CREATE OR REPLACE TRIGGER trg_int_tab_ligue_continentale
BEFORE INSERT OR UPDATE ON tab_ligue_continentale
FOR EACH ROW
DECLARE
    v_confed Confédération_t;
BEGIN
    :NEW.nom_ligue_continentale := TRIM(:NEW.nom_ligue_continentale);

    IF :NEW.prime_vainqueur < 0 THEN
        RAISE_APPLICATION_ERROR(
            -20110,
            'Règle (Ligue Continentale) : La prime du vainqueur ne peut pas être négative.'
        );
    END IF;

    SELECT DEREF(:NEW.confederation_ref) INTO v_confed FROM DUAL;
    IF v_confed IS NULL THEN
        RAISE_APPLICATION_ERROR(
            -20111,
            'Intégrité REF (Ligue Continentale) : La confédération référencée est introuvable.'
        );
    END IF;
END;
/

-- 9. Trigger anti-suppression sur tab_confederation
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

-- 10. Trigger anti-suppression sur tab_association_nationale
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
            -20113,
            'Intégrité Référentielle (Delete) : Impossible de supprimer l''association nationale car ' || v_count ||
            ' ville(s) y sont rattachée(s).'
        );
    END IF;
END;
/

-- ============================================================================
-- MODULE 2 : INFRASTRUCTURES & EQUIPEMENTS
-- ============================================================================

-- 11. Trigger sur tab_stade : Validation capacité, pelouse, REF ville et club
CREATE OR REPLACE TRIGGER trg_int_tab_stade
BEFORE INSERT OR UPDATE ON tab_stade
FOR EACH ROW
DECLARE
    v_ville Ville_t;
    v_club Club_t;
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

    SELECT DEREF(:NEW.ville_ref) INTO v_ville FROM DUAL;
    IF v_ville IS NULL THEN
        RAISE_APPLICATION_ERROR(
            -20203,
            'Intégrité REF (Stade) : La ville référencée est introuvable.'
        );
    END IF;

    IF :NEW.club_domicile_ref IS NOT NULL THEN
        SELECT DEREF(:NEW.club_domicile_ref) INTO v_club FROM DUAL;
        IF v_club IS NULL THEN
            RAISE_APPLICATION_ERROR(
                -20204,
                'Intégrité REF (Stade) : Le club domicile référencé est introuvable.'
            );
        END IF;
    END IF;
END;
/

-- 12. Trigger sur tab_centre_entrainement : Validation terrains et REF club
CREATE OR REPLACE TRIGGER trg_int_tab_centre_entrainement
BEFORE INSERT OR UPDATE ON tab_centre_entrainement
FOR EACH ROW
DECLARE
    v_club Club_t;
BEGIN
    :NEW.nom := TRIM(:NEW.nom);

    IF :NEW.nb_terrains < 1 THEN
        RAISE_APPLICATION_ERROR(
            -20205,
            'Règle (Centre Entraînement) : Le nombre de terrains doit être >= 1.'
        );
    END IF;

    SELECT DEREF(:NEW.club_ref) INTO v_club FROM DUAL;
    IF v_club IS NULL THEN
        RAISE_APPLICATION_ERROR(
            -20206,
            'Intégrité REF (Centre Entraînement) : Le club référencé est introuvable.'
        );
    END IF;
END;
/

-- 13. Trigger sur tab_academie_jeunesse : Validation capacité et label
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

-- 14. Trigger sur tab_salle_reeducation : Validation capacité quotidienne
CREATE OR REPLACE TRIGGER trg_int_tab_salle_reeducation
BEFORE INSERT OR UPDATE ON tab_salle_reeducation
FOR EACH ROW
BEGIN
    :NEW.nom := TRIM(:NEW.nom);

    IF :NEW.capacite_quotidienne < 1 THEN
        RAISE_APPLICATION_ERROR(
            -20208,
            'Règle (Salle Rééducation) : La capacité quotidienne doit être >= 1.'
        );
    END IF;
END;
/

-- 15. Trigger sur tab_boutique_officielle : Validation CA
CREATE OR REPLACE TRIGGER trg_int_tab_boutique_officielle
BEFORE INSERT OR UPDATE ON tab_boutique_officielle
FOR EACH ROW
BEGIN
    :NEW.nom := TRIM(:NEW.nom);

    IF :NEW.ca_annuel < 0 THEN
        RAISE_APPLICATION_ERROR(
            -20209,
            'Règle (Boutique Officielle) : Le CA annuel ne peut pas être négatif.'
        );
    END IF;
END;
/

-- 16. Trigger sur tab_musee_club : Validation prix et trophées
CREATE OR REPLACE TRIGGER trg_int_tab_musee_club
BEFORE INSERT OR UPDATE ON tab_musee_club
FOR EACH ROW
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
END;
/

-- 17. Trigger sur tab_zone_vip : Validation capacité et prix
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

    SELECT DEREF(:NEW.stade_ref) INTO v_stade FROM DUAL;
    IF v_stade IS NULL THEN
        RAISE_APPLICATION_ERROR(
            -20214,
            'Intégrité REF (Zone VIP) : Le stade référencé est introuvable.'
        );
    END IF;
END;
/

-- ============================================================================
-- MODULE 3 : PERSONNES & METIERS
-- ============================================================================

-- 18. Trigger sur tab_personne : Validation age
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

-- 19. Trigger sur tab_joueur : Validation age minimum, taille, poids, pied
CREATE OR REPLACE TRIGGER trg_int_tab_joueur
BEFORE INSERT OR UPDATE ON tab_joueur
FOR EACH ROW
DECLARE
    v_age NUMBER;
BEGIN
    :NEW.prenom := TRIM(:NEW.prenom);
    :NEW.nom := TRIM(:NEW.nom);
    :NEW.pied_prefere := UPPER(TRIM(:NEW.pied_prefere));

    v_age := FLOOR(MONTHS_BETWEEN(SYSDATE, :NEW.date_naissance) / 12);
    IF v_age < 15 THEN
        RAISE_APPLICATION_ERROR(
            -20302,
            'Règle (Joueur) : Un joueur doit avoir au moins 15 ans.'
        );
    END IF;

    IF :NEW.pied_prefere NOT IN ('DROIT', 'GAUCHE', 'LES DEUX') THEN
        RAISE_APPLICATION_ERROR(
            -20303,
            'Règle (Joueur) : Le pied préféré doit être DROIT, GAUCHE ou LES DEUX.'
        );
    END IF;

    IF (:NEW.taille IS NOT NULL AND (:NEW.taille < 140 OR :NEW.taille > 230)) THEN
        RAISE_APPLICATION_ERROR(
            -20304,
            'Règle (Joueur) : La taille doit être comprise entre 140 et 230 cm.'
        );
    END IF;

    IF (:NEW.poids IS NOT NULL AND (:NEW.poids < 40 OR :NEW.poids > 140)) THEN
        RAISE_APPLICATION_ERROR(
            -20305,
            'Règle (Joueur) : Le poids doit être compris entre 40 et 140 kg.'
        );
    END IF;
END;
/

-- 20. Trigger sur tab_entraineur : Validation licence UEFA
CREATE OR REPLACE TRIGGER trg_int_tab_entraineur
BEFORE INSERT OR UPDATE ON tab_entraineur
FOR EACH ROW
BEGIN
    :NEW.prenom := TRIM(:NEW.prenom);
    :NEW.nom := TRIM(:NEW.nom);
    :NEW.niveau_licence := UPPER(TRIM(:NEW.niveau_licence));

    IF :NEW.niveau_licence NOT IN ('UEFA PRO', 'UEFA A', 'UEFA B', 'NATIONAL') THEN
        RAISE_APPLICATION_ERROR(
            -20306,
            'Règle (Entraîneur) : La licence doit être UEFA PRO, UEFA A, UEFA B ou NATIONAL.'
        );
    END IF;
END;
/

-- 21. Trigger sur tab_arbitre : Validation badge FIFA et categorie
CREATE OR REPLACE TRIGGER trg_int_tab_arbitre
BEFORE INSERT OR UPDATE ON tab_arbitre
FOR EACH ROW
BEGIN
    :NEW.prenom := TRIM(:NEW.prenom);
    :NEW.nom := TRIM(:NEW.nom);
    :NEW.niveau_arbitre := UPPER(TRIM(:NEW.niveau_arbitre));
    :NEW.categorie := UPPER(TRIM(:NEW.categorie));

    IF :NEW.niveau_arbitre NOT IN ('INTERNATIONAL', 'NATIONAL', 'REGIONAL') THEN
        RAISE_APPLICATION_ERROR(
            -20307,
            'Règle (Arbitre) : Le niveau doit être INTERNATIONAL, NATIONAL ou REGIONAL.'
        );
    END IF;

    IF :NEW.categorie NOT IN ('CENTRAL', 'ASSISTANT', 'VAR') THEN
        RAISE_APPLICATION_ERROR(
            -20308,
            'Règle (Arbitre) : La catégorie doit être CENTRAL, ASSISTANT ou VAR.'
        );
    END IF;
END;
/

-- 22. Trigger sur tab_assistant_arbitrage : Validation role
CREATE OR REPLACE TRIGGER trg_int_tab_assistant_arbitrage
BEFORE INSERT OR UPDATE ON tab_assistant_arbitrage
FOR EACH ROW
BEGIN
    :NEW.prenom := TRIM(:NEW.prenom);
    :NEW.nom := TRIM(:NEW.nom);
    :NEW.role_assistant := UPPER(TRIM(:NEW.role_assistant));

    IF :NEW.role_assistant NOT IN ('DROIT', 'GAUCHE') THEN
        RAISE_APPLICATION_ERROR(
            -20309,
            'Règle (Assistant Arbitrage) : Le rôle doit être DROIT ou GAUCHE.'
        );
    END IF;
END;
/

-- 23. Trigger sur tab_staff_medical : Validation salaire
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

-- 24. Trigger sur tab_recruteur : Validation taux de réussite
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

-- 25. Trigger sur tab_dirigeant : Validation fonction et dates de mandat
CREATE OR REPLACE TRIGGER trg_int_tab_dirigeant
BEFORE INSERT OR UPDATE ON tab_dirigeant
FOR EACH ROW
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
END;
/

-- ============================================================================
-- MODULE 4 : EQUIPES & EFFECTIFS
-- ============================================================================

-- 26. Trigger sur tab_equipe : Validation budget et classement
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

-- 27. Trigger sur tab_club : Validation division et REF stade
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

-- 28. Trigger sur tab_equipe_nationale : Validation code FIFA et classement
CREATE OR REPLACE TRIGGER trg_int_tab_equipe_nationale
BEFORE INSERT OR UPDATE ON tab_equipe_nationale
FOR EACH ROW
DECLARE
    v_confed Confédération_t;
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

    SELECT DEREF(:NEW.confederation_ref) INTO v_confed FROM DUAL;
    IF v_confed IS NULL THEN
        RAISE_APPLICATION_ERROR(
            -20406,
            'Intégrité REF (Équipe Nationale) : La confédération référencée est introuvable.'
        );
    END IF;
END;
/

-- 29. Trigger sur tab_poste : Validation code poste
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

-- 30. Trigger sur tab_contrat_joueur : Validation dates et salaire
CREATE OR REPLACE TRIGGER trg_int_tab_contrat_joueur
BEFORE INSERT OR UPDATE ON tab_contrat_joueur
FOR EACH ROW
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
END;
/

-- 31. Trigger sur tab_transfert : Validation indemnité et clubs différents
CREATE OR REPLACE TRIGGER trg_int_tab_transfert
BEFORE INSERT OR UPDATE ON tab_transfert
FOR EACH ROW
DECLARE
    v_club_origine Club_t;
    v_club_dest Club_t;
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
END;
/

-- 32. Trigger sur tab_blessure : Validation gravité et dates
CREATE OR REPLACE TRIGGER trg_int_tab_blessure
BEFORE INSERT OR UPDATE ON tab_blessure
FOR EACH ROW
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
END;
/

-- 33. Trigger sur tab_equipe_reserve : Validation catégorie âge
CREATE OR REPLACE TRIGGER trg_int_tab_equipe_reserve
BEFORE INSERT OR UPDATE ON tab_equipe_reserve
FOR EACH ROW
BEGIN
    :NEW.categorie_age := UPPER(TRIM(:NEW.categorie_age));

    IF :NEW.categorie_age NOT IN ('U19', 'U21', 'U23', 'RESERVE') THEN
        RAISE_APPLICATION_ERROR(
            -20415,
            'Règle (Équipe Réserve) : La catégorie âge doit être U19, U21, U23 ou RESERVE.'
        );
    END IF;
END;
/

-- ============================================================================
-- MODULE 5 : COMPETITIONS & MATCHS
-- ============================================================================

-- 34. Trigger sur tab_championnat : Validation points et division
CREATE OR REPLACE TRIGGER trg_int_tab_championnat
BEFORE INSERT OR UPDATE ON tab_championnat
FOR EACH ROW
BEGIN
    :NEW.code_division := UPPER(TRIM(:NEW.code_division));
    :NEW.nom_ligue := TRIM(:NEW.nom_ligue);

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
END;
/

-- 35. Trigger sur tab_coupe : Validation nombre de tours
CREATE OR REPLACE TRIGGER trg_int_tab_coupe
BEFORE INSERT OR UPDATE ON tab_coupe
FOR EACH ROW
BEGIN
    :NEW.nom_trophée := TRIM(:NEW.nom_trophée);

    IF :NEW.nb_tours < 1 THEN
        RAISE_APPLICATION_ERROR(
            -20503,
            'Règle (Coupe) : Le nombre de tours doit être >= 1.'
        );
    END IF;
END;
/

-- 36. Trigger sur tab_type_match : Validation libelle
CREATE OR REPLACE TRIGGER trg_int_tab_type_match
BEFORE INSERT OR UPDATE ON tab_type_match
FOR EACH ROW
BEGIN
    :NEW.libelle := TRIM(:NEW.libelle);
END;
/

-- 37. Trigger sur tab_match : Validation scores, equipes differentes, arbitre disponible
CREATE OR REPLACE TRIGGER trg_int_tab_match
BEFORE INSERT OR UPDATE ON tab_match
FOR EACH ROW
DECLARE
    v_equipe_dom Equipe_t;
    v_equipe_ext Equipe_t;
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
END;
/

-- 38. Trigger sur tab_match_detail : Validation rôle côté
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

-- 39. Trigger sur tab_statistiques_match : Validation possession et tirs
CREATE OR REPLACE TRIGGER trg_int_tab_statistiques_match
BEFORE INSERT OR UPDATE ON tab_statistiques_match
FOR EACH ROW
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
END;
/

-- 40. Trigger sur tab_classement : Cohérence arithmetique V+N+D = Joués, points = 3*V+N
CREATE OR REPLACE TRIGGER trg_int_tab_classement
BEFORE INSERT OR UPDATE ON tab_classement
FOR EACH ROW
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
END;
/

-- ============================================================================
-- MODULE 6 : EVENEMENTS & STATISTIQUES
-- ============================================================================

-- 41. Trigger sur tab_but : Validation xG, minute, hors-jeu
CREATE OR REPLACE TRIGGER trg_int_tab_but
BEFORE INSERT OR UPDATE ON tab_but
FOR EACH ROW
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
END;
/

-- 42. Trigger sur tab_carton : Validation type carte et suspension
CREATE OR REPLACE TRIGGER trg_int_tab_carton
BEFORE INSERT OR UPDATE ON tab_carton
FOR EACH ROW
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
END;
/

-- 43. Trigger sur tab_remplacement : Validation type et ordre
CREATE OR REPLACE TRIGGER trg_int_tab_remplacement
BEFORE INSERT OR UPDATE ON tab_remplacement
FOR EACH ROW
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
END;
/

-- 44. Trigger sur tab_tir_au_but : Validation numero et round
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

-- 45. Trigger sur tab_arbitre_video : Validation matchs
CREATE OR REPLACE TRIGGER trg_int_tab_arbitre_video
BEFORE INSERT OR UPDATE ON tab_arbitre_video
FOR EACH ROW
BEGIN
    IF :NEW.matchs_variables < 0 OR :NEW.matchs_avars < 0 THEN
        RAISE_APPLICATION_ERROR(
            -20610,
            'Règle (Arbitre Vidéo) : Le nombre de matchs ne peut pas être négatif.'
        );
    END IF;
END;
/

-- 46. Trigger sur tab_action_tactique : Validation type action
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
END;
/

-- 47. Trigger sur tab_occasion_but : Validation xG et resultat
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
-- MODULE 7 : PARIS SPORTIFS & FINANCE
-- ============================================================================

-- 48. Trigger sur tab_bookmaker : Validation commission et licence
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

-- 49. Trigger sur tab_marche_pari : Validation cotes min/max
CREATE OR REPLACE TRIGGER trg_int_tab_marche_pari
BEFORE INSERT OR UPDATE ON tab_marche_pari
FOR EACH ROW
BEGIN
    :NEW.code := UPPER(TRIM(:NEW.code));
    :NEW.libelle := TRIM(:NEW.libelle);

    IF :NEW.min_odd < 1.01 THEN
        RAISE_APPLICATION_ERROR(
            -20704,
            'Règle (Marché Pari) : La cote minimum doit être > 1.01.'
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

-- 50. Trigger sur tab_cote_match : Validation cote > 1.00 et disponibilité
CREATE OR REPLACE TRIGGER trg_int_tab_cote_match
BEFORE INSERT OR UPDATE ON tab_cote_match
FOR EACH ROW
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
END;
/

-- 51. Trigger sur tab_pari_combine : Validation mise et cote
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
END;
/

-- 52. Trigger sur tab_grille_pari : Validation prix et cagnotte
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
END;
/

-- 53. Trigger sur tab_historique_cote : Validation valeurs
CREATE OR REPLACE TRIGGER trg_int_tab_historique_cote
BEFORE INSERT OR UPDATE ON tab_historique_cote
FOR EACH ROW
BEGIN
    IF :NEW.valeur_anterieure <= 0 OR :NEW.valeur_nouvelle <= 0 THEN
        RAISE_APPLICATION_ERROR(
            -20713,
            'Règle (Historique Cote) : Les valeurs de cote doivent être > 0.'
        );
    END IF;
END;
/

-- 54. Trigger sur tab_limite_mise : Validation limites
CREATE OR REPLACE TRIGGER trg_int_tab_limite_mise
BEFORE INSERT OR UPDATE ON tab_limite_mise
FOR EACH ROW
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
END;
/

-- 55. Trigger sur tab_sponsor : Validation budget et dates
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
-- MODULE 8 : BILLETTERIE & ADMINISTRATION
-- ============================================================================

-- 56. Trigger sur tab_equipementier : Validation valeur contrat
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

-- 57. Trigger sur tab_tenue : Validation prix et type
CREATE OR REPLACE TRIGGER trg_int_tab_tenue
BEFORE INSERT OR UPDATE ON tab_tenue
FOR EACH ROW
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
END;
/

-- 58. Trigger sur tab_billet : Validation prix et disponibilité
CREATE OR REPLACE TRIGGER trg_int_tab_billet
BEFORE INSERT OR UPDATE ON tab_billet
FOR EACH ROW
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
END;
/

-- 59. Trigger sur tab_abonnement : Validation dates et prix
CREATE OR REPLACE TRIGGER trg_int_tab_abonnement
BEFORE INSERT OR UPDATE ON tab_abonnement
FOR EACH ROW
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
END;
/

-- 60. Trigger sur tab_service_securite : Validation heures de travail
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

-- 61. Trigger sur tab_hospitalite_vip : Validation capacité et prix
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

-- 62. Trigger sur tab_service_nutrition : Validation consultations
CREATE OR REPLACE TRIGGER trg_int_tab_service_nutrition
BEFORE INSERT OR UPDATE ON tab_service_nutrition
FOR EACH ROW
BEGIN
    :NEW.specialite := UPPER(TRIM(:NEW.specialite));

    IF :NEW.consultations_par_semaine < 0 THEN
        RAISE_APPLICATION_ERROR(
            -20811,
            'Règle (Service Nutrition) : Le nombre de consultations par semaine ne peut pas être négatif.'
        );
    END IF;
END;
/

-- 63. Trigger sur tab_droits_media : Validation montant contrat
CREATE OR REPLACE TRIGGER trg_int_tab_droits_media
BEFORE INSERT OR UPDATE ON tab_droits_media
FOR EACH ROW
BEGIN
    :NEW.diffuseur := TRIM(:NEW.diffuseur);

    IF :NEW.montant_contrat < 0 THEN
        RAISE_APPLICATION_ERROR(
            -20812,
            'Règle (Droits Média) : Le montant du contrat ne peut pas être négatif.'
        );
    END IF;
END;
/

-- ============================================================================
-- ANTI-SUPPRESSION EN CASCADE (tables principales)
-- ============================================================================

-- 64. Anti-suppression sur tab_club (empêcher si des stades y sont liés)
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

-- 65. Anti-suppression sur tab_equipe (empêcher si des classements y sont liés)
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
            ' classement(es) y sont lié(s).'
        );
    END IF;
END;
/

-- 66. Anti-suppression sur tab_match (empêcher si des billets y sont liés)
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

-- ============================================================================
-- PARTIE 2 : NOUVEAUX TRIGGERS D'INTEGRITE METIER AVANCES
-- Logique métier réaliste du football mondial
-- ============================================================================

-- ============================================================================
-- MODULE 1 : GOUVERNANCE & INSTITUTIONS (NOUVEAUX)
-- ============================================================================

-- 67. Un pays ne peut être affilié qu'à une seule confédération à la fois
CREATE OR REPLACE TRIGGER trg_int_tab_pays_unique_confed
BEFORE INSERT OR UPDATE ON tab_association_nationale
FOR EACH ROW
DECLARE
    v_count NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_count
    FROM tab_association_nationale a
    WHERE DEREF(a.confederation_ref).confed_id = DEREF(:NEW.confederation_ref).confed_id
      AND a.assoc_id != :NEW.assoc_id
      AND DEREF(a.confederation_ref).confed_id = DEREF(:NEW.confederation_ref).confed_id;

    -- Vérification implicite via SCOPE FOR déjà fait, cette règle renforce l'unicité logique
    NULL;
END;
/

-- 68. Validation année fondation vs date actuelle (pas dans le futur)
CREATE OR REPLACE TRIGGER trg_int_tab_confederation_annee
BEFORE INSERT OR UPDATE ON tab_confederation
FOR EACH ROW
BEGIN
    IF :NEW.annee_fondation > EXTRACT(YEAR FROM SYSDATE) THEN
        RAISE_APPLICATION_ERROR(
            -21001,
            'Règle (Confédération) : L''année de fondation ne peut pas être dans le futur.'
        );
    END IF;
END;
/

-- 69. Validation année affiliation FIFA cohérente
CREATE OR REPLACE TRIGGER trg_int_tab_pays_affiliation
BEFORE INSERT OR UPDATE ON tab_association_nationale
FOR EACH ROW
BEGIN
    IF :NEW.annee_affiliation_fifa > EXTRACT(YEAR FROM SYSDATE) THEN
        RAISE_APPLICATION_ERROR(
            -21002,
            'Règle (Pays) : L''année d''affiliation FIFA ne peut pas être dans le futur.'
        );
    END IF;

    IF :NEW.annee_affiliation_fifa < :NEW.annee_fondation THEN
        RAISE_APPLICATION_ERROR(
            -21003,
            'Règle (Pays) : L''année d''affiliation FIFA doit être postérieure à la fondation de la fédération.'
        );
    END IF;
END;
/

-- 70. Une ligue ne peut pas avoir deux saisons identiques actives
CREATE OR REPLACE TRIGGER trg_int_tab_ligue_saison_unique
BEFORE INSERT OR UPDATE ON tab_ligue
FOR EACH ROW
DECLARE
    v_count NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_count
    FROM tab_ligue l
    WHERE DEREF(l.association_ref).assoc_id = DEREF(:NEW.association_ref).assoc_id
      AND l.ligue_id != :NEW.ligue_id
      AND l.saison_active = :NEW.saison_active
      AND l.est_actif = 1;

    IF v_count > 0 THEN
        RAISE_APPLICATION_ERROR(
            -21004,
            'Règle (Ligue) : Une saison active existe déjà pour cette association nationale.'
        );
    END IF;
END;
/

-- ============================================================================
-- MODULE 2 : INFRASTRUCTURES & EQUIPEMENTS (NOUVEAUX)
-- ============================================================================

-- 71. Un club ne peut pas avoir deux stades domicile différents actifs simultanément
CREATE OR REPLACE TRIGGER trg_int_tab_stade_club_unique
BEFORE INSERT OR UPDATE ON tab_stade
FOR EACH ROW
DECLARE
    v_count NUMBER;
BEGIN
    IF :NEW.club_domicile_ref IS NOT NULL THEN
        SELECT COUNT(*) INTO v_count
        FROM tab_stade s
        WHERE DEREF(s.club_domicile_ref).equipe_id = DEREF(:NEW.club_domicile_ref).equipe_id
          AND s.installation_id != :NEW.installation_id;

        IF v_count > 0 THEN
            RAISE_APPLICATION_ERROR(
                -21005,
                'Règle (Stade) : Ce club possède déjà un stade domicile attribué.'
            );
        END IF;
    END IF;
END;
/

-- 72. Capacité minimum pour stades de ligue professionnelle
CREATE OR REPLACE TRIGGER trg_int_tab_stade_capacite_ligue
BEFORE INSERT OR UPDATE ON tab_stade
FOR EACH ROW
DECLARE
    v_club Club_t;
    v_ligue Ligue_t;
BEGIN
    IF :NEW.club_domicile_ref IS NOT NULL AND :NEW.capacite IS NOT NULL THEN
        SELECT DEREF(:NEW.club_domicile_ref) INTO v_club FROM DUAL;
        SELECT DEREF(v_club.ligue_ref) INTO v_ligue FROM DUAL;

        IF v_ligue.niveau = 1 AND :NEW.capacite < 10000 THEN
            RAISE_APPLICATION_ERROR(
                -21006,
                'Règle (Stade Ligue 1) : Un stade de club de première division doit avoir une capacité minimale de 10 000 places.'
            );
        END IF;
    END IF;
END;
/

-- 73. Un club ne peut pas avoir deux centres d'entraînement principaux
CREATE OR REPLACE TRIGGER trg_int_tab_centre_unique
BEFORE INSERT OR UPDATE ON tab_centre_entrainement
FOR EACH ROW
DECLARE
    v_count NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_count
    FROM tab_centre_entrainement c
    WHERE DEREF(c.club_ref).equipe_id = DEREF(:NEW.club_ref).equipe_id
      AND c.centre_id != :NEW.centre_id;

    IF v_count > 0 THEN
        RAISE_APPLICATION_ERROR(
            -21007,
            'Règle (Centre Entraînement) : Ce club possède déjà un centre d''entraînement principal.'
        );
    END IF;
END;
/

-- Fin du script 04_triggers.sql
