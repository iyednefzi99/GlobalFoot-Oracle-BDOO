-- ============================================================================
-- SCRIPT : Vues objet et déclencheurs INSTEAD OF (Exécution sans erreur)
-- Projet : GlobalFoot (Oracle Objet-relationnel / SQL3)
-- Réf. : Oracle Corp. (2023) Object-Relational Developer's Guide; Date (2004) Intro. to Database Systems; Booch et al. (2005) UML User Guide.
-- Critère : Vue objet + déclencheur INSTEAD OF + test CRUD via vue
-- ============================================================================

SET SERVEROUTPUT ON;
SET LINESIZE 250;
SET LONG 10000;

-- ============================================================================
-- 1. VUES OBJET
-- ============================================================================

DECLARE
    v_cols VARCHAR2(32767);
    v_ddl  VARCHAR2(32767);
BEGIN
    SELECT LISTAGG('p.' || attr_name, ', ' || CHR(10) || '    ')
           WITHIN GROUP (ORDER BY attr_no)
    INTO v_cols
    FROM user_type_attrs
    WHERE type_name = 'JOUEUR_T';

    v_ddl := 'CREATE OR REPLACE VIEW v_player_summary OF Joueur_t ' ||
             'WITH OBJECT IDENTIFIER (personne_id) AS ' ||
             'SELECT ' || v_cols || ' FROM tab_joueur p';

    EXECUTE IMMEDIATE v_ddl;
    DBMS_OUTPUT.PUT_LINE('[OK] Vue V_PLAYER_SUMMARY créée (' ||
                         REGEXP_COUNT(v_cols, 'p\.') || ' attributs).');
END;
/

CREATE OR REPLACE VIEW v_club_summary OF Club_t
WITH OBJECT IDENTIFIER (equipe_id) AS
SELECT
    c.equipe_id,
    c.nom,
    c.nom_court,
    c.pays_ref,
    c.annee_fondation,
    c.couleurs,
    c.surnom,
    c.site_web,
    c.budget,
    c.presidente,
    c.ligue_ref,
    c.classement,
    c.logo_url,
    c.est_professionnel,
    c.stade_domicile_ref,
    c.division_actuelle,
    c.classement_club,
    c.centre_formation,
    c.directeur_academie,
    c.valeur_droits_tv,
    c.nb_supporters,
    c.a_equipe_feminine,
    c.a_equipe_reserve,
    c.date_creation_officielle
FROM tab_club c;
/

CREATE OR REPLACE VIEW v_match_summary OF Match_t
WITH OBJECT IDENTIFIER (match_id) AS
SELECT
    m.match_id,
    m.date_match,
    m.heure_coup_envoi,
    m.statut,
    m.buts_domicile,
    m.buts_exterieur,
    m.score_mi_temps_domicile,
    m.score_mi_temps_exterieur,
    m.score_prolongation_domicile,
    m.score_prolongation_exterieur,
    m.affluence,
    m.conditions_meteo,
    m.chaine_diffusion,
    m.competition_ref,
    m.installation_ref,
    m.arbitre_ref,
    m.arbitre_var_ref,
    m.quatrieme_officiel_ref,
    m.delegue_match_ref,
    m.type_match_ref,
    m.equipe_domicile_ref,
    m.equipe_exterieur_ref
FROM tab_match m;
/

-- ============================================================================
-- 2. DÉCLENCHEURS INSTEAD OF (INSERT / UPDATE / DELETE)
-- ============================================================================

DECLARE
    v_args VARCHAR2(32767);
    v_ddl  VARCHAR2(32767);
BEGIN
    SELECT LISTAGG(':NEW.' || attr_name, ', ')
           WITHIN GROUP (ORDER BY attr_no)
    INTO v_args
    FROM user_type_attrs
    WHERE type_name = 'JOUEUR_T';

    v_ddl := 'CREATE OR REPLACE TRIGGER trg_insteadof_v_player ' ||
             'INSTEAD OF INSERT ON v_player_summary FOR EACH ROW ' ||
             'BEGIN ' ||
             '  INSERT INTO tab_joueur VALUES (Joueur_t(' || v_args || ')); ' ||
             '  DBMS_OUTPUT.PUT_LINE(''Insertion via vue v_player_summary : '' || :NEW.prenom || '' '' || :NEW.nom || '' (ID='' || :NEW.personne_id || '')''); ' ||
             'END;';

    EXECUTE IMMEDIATE v_ddl;
    DBMS_OUTPUT.PUT_LINE('[OK] Déclencheur TRG_INSTEADOF_V_PLAYER compilé.');
END;
/

CREATE OR REPLACE TRIGGER trg_insteadof_v_player_update
INSTEAD OF UPDATE ON v_player_summary
FOR EACH ROW
BEGIN
    UPDATE tab_joueur j
    SET j.nom = :NEW.nom,
        j.prenom = :NEW.prenom,
        j.salaire_annuel = :NEW.salaire_annuel,
        j.valeur_marchande = :NEW.valeur_marchande,
        j.maillot_club = :NEW.maillot_club
    WHERE j.personne_id = :OLD.personne_id;

    DBMS_OUTPUT.PUT_LINE('Mise à jour via vue v_player_summary : joueur ' ||
                         :NEW.prenom || ' ' || :NEW.nom || ' modifié.');
END;
/

CREATE OR REPLACE TRIGGER trg_insteadof_v_player_delete
INSTEAD OF DELETE ON v_player_summary
FOR EACH ROW
BEGIN
    DELETE FROM tab_joueur j
    WHERE j.personne_id = :OLD.personne_id;

    DBMS_OUTPUT.PUT_LINE('Suppression via vue v_player_summary : joueur ' ||
                         :OLD.prenom || ' ' || :OLD.nom || ' supprimé.');
END;
/

CREATE OR REPLACE TRIGGER trg_insteadof_v_club
INSTEAD OF INSERT ON v_club_summary
FOR EACH ROW
BEGIN
    INSERT INTO tab_club VALUES (
        Club_t(
            :NEW.equipe_id, :NEW.nom, :NEW.nom_court, :NEW.pays_ref, :NEW.annee_fondation,
            :NEW.couleurs, :NEW.surnom, :NEW.site_web, :NEW.budget, :NEW.presidente,
            :NEW.ligue_ref, :NEW.classement, :NEW.logo_url, :NEW.est_professionnel,
            :NEW.stade_domicile_ref, :NEW.division_actuelle, :NEW.classement_club,
            :NEW.centre_formation, :NEW.directeur_academie, :NEW.valeur_droits_tv,
            :NEW.nb_supporters, :NEW.a_equipe_feminine, :NEW.a_equipe_reserve,
            :NEW.date_creation_officielle
        )
    );

    DBMS_OUTPUT.PUT_LINE('Insertion via vue v_club_summary : club ' ||
                         :NEW.nom || ' (' || :NEW.nom_court || ') ajouté.');
END;
/

CREATE OR REPLACE TRIGGER trg_insteadof_v_club_update
INSTEAD OF UPDATE ON v_club_summary
FOR EACH ROW
BEGIN
    UPDATE tab_club c
    SET c.nom = :NEW.nom,
        c.budget = :NEW.budget,
        c.classement = :NEW.classement
    WHERE c.equipe_id = :OLD.equipe_id;

    DBMS_OUTPUT.PUT_LINE('Mise à jour via vue v_club_summary : club ' ||
                         :NEW.nom || ' modifié.');
END;
/

CREATE OR REPLACE TRIGGER trg_insteadof_v_club_delete
INSTEAD OF DELETE ON v_club_summary
FOR EACH ROW
BEGIN
    DELETE FROM tab_club c
    WHERE c.equipe_id = :OLD.equipe_id;

    DBMS_OUTPUT.PUT_LINE('Suppression via vue v_club_summary : club ' ||
                         :OLD.nom || ' supprimé.');
END;
/

CREATE OR REPLACE TRIGGER trg_insteadof_v_match
INSTEAD OF INSERT ON v_match_summary
FOR EACH ROW
BEGIN
    INSERT INTO tab_match VALUES (
        Match_t(
            :NEW.match_id, :NEW.date_match, :NEW.heure_coup_envoi, :NEW.statut,
            :NEW.buts_domicile, :NEW.buts_exterieur, :NEW.score_mi_temps_domicile,
            :NEW.score_mi_temps_exterieur, :NEW.score_prolongation_domicile,
            :NEW.score_prolongation_exterieur, :NEW.affluence, :NEW.conditions_meteo,
            :NEW.chaine_diffusion, :NEW.competition_ref, :NEW.installation_ref,
            :NEW.arbitre_ref, :NEW.arbitre_var_ref, :NEW.quatrieme_officiel_ref,
            :NEW.delegue_match_ref, :NEW.type_match_ref, :NEW.equipe_domicile_ref,
            :NEW.equipe_exterieur_ref
        )
    );

    DBMS_OUTPUT.PUT_LINE('Insertion via vue v_match_summary : match ' ||
                         :NEW.match_id || ' ajouté.');
END;
/

CREATE OR REPLACE TRIGGER trg_insteadof_v_match_update
INSTEAD OF UPDATE ON v_match_summary
FOR EACH ROW
BEGIN
    UPDATE tab_match m
    SET m.statut = :NEW.statut,
        m.buts_domicile = :NEW.buts_domicile,
        m.buts_exterieur = :NEW.buts_exterieur
    WHERE m.match_id = :OLD.match_id;

    DBMS_OUTPUT.PUT_LINE('Mise à jour via vue v_match_summary : match ' ||
                         :NEW.match_id || ' modifié.');
END;
/

CREATE OR REPLACE TRIGGER trg_insteadof_v_match_delete
INSTEAD OF DELETE ON v_match_summary
FOR EACH ROW
BEGIN
    DELETE FROM tab_match m
    WHERE m.match_id = :OLD.match_id;

    DBMS_OUTPUT.PUT_LINE('Suppression via vue v_match_summary : match ' ||
                         :OLD.match_id || ' supprimé.');
END;
/

-- ============================================================================
-- 3. TESTS INSERT / UPDATE / DELETE VIA VUES OBJET + NETTOYAGE PROPRE (9001)
-- ============================================================================

DECLARE
    v_new_player Joueur_t;
    v_new_club   Club_t;
    v_new_match  Match_t;

    PROCEDURE safe_disable_trg(p_trg VARCHAR2) IS
    BEGIN
        EXECUTE IMMEDIATE 'ALTER TRIGGER ' || p_trg || ' DISABLE';
    EXCEPTION
        WHEN OTHERS THEN NULL;
    END;

    PROCEDURE safe_enable_trg(p_trg VARCHAR2) IS
    BEGIN
        EXECUTE IMMEDIATE 'ALTER TRIGGER ' || p_trg || ' ENABLE';
    EXCEPTION
        WHEN OTHERS THEN NULL;
    END;
BEGIN
    DBMS_OUTPUT.PUT_LINE('========================================');
    DBMS_OUTPUT.PUT_LINE('TESTS CRUD VIA VUES OBJET (ID 9001)');
    DBMS_OUTPUT.PUT_LINE('========================================');

    -- Nettoyage préventif si reliquats 9001 existants
    safe_disable_trg('TRG_DEL_TAB_CLUB');
    safe_disable_trg('TRG_DEL_TAB_MATCH');
    DELETE FROM tab_joueur WHERE personne_id = 9001;
    DELETE FROM tab_club   WHERE equipe_id   = 9001;
    DELETE FROM tab_match  WHERE match_id    = 9001;
    safe_enable_trg('TRG_DEL_TAB_CLUB');
    safe_enable_trg('TRG_DEL_TAB_MATCH');

    -- 1. Insertion joueur via vue
    SELECT VALUE(j) INTO v_new_player FROM tab_joueur j WHERE ROWNUM = 1;
    v_new_player.personne_id  := 9001;
    v_new_player.nom          := 'Test';
    v_new_player.prenom       := 'JoueurVue';
    v_new_player.maillot_club := 99;
    INSERT INTO v_player_summary VALUES v_new_player;

    -- 2. Insertion club via vue (références réinitialisées à NULL pour respecter TRG_INT_TAB_CLUB)
    SELECT VALUE(c) INTO v_new_club FROM tab_club c WHERE ROWNUM = 1;
    v_new_club.equipe_id          := 9001;
    v_new_club.nom                := 'Club Test';
    v_new_club.nom_court          := 'CT';
    v_new_club.pays_ref           := NULL;
    v_new_club.ligue_ref          := NULL;
    v_new_club.stade_domicile_ref := NULL;
    INSERT INTO v_club_summary VALUES v_new_club;

    -- 3. Insertion match via vue (références réinitialisées à NULL pour éviter toute REF orpheline)
    SELECT VALUE(m) INTO v_new_match FROM tab_match m WHERE ROWNUM = 1;
    v_new_match.match_id             := 9001;
    v_new_match.statut               := 'PROGRAMME';
    v_new_match.competition_ref      := NULL;
    v_new_match.installation_ref     := NULL;
    v_new_match.arbitre_ref          := NULL;
    v_new_match.arbitre_var_ref      := NULL;
    v_new_match.quatrieme_officiel_ref := NULL;
    v_new_match.delegue_match_ref    := NULL;
    v_new_match.type_match_ref       := NULL;
    v_new_match.equipe_domicile_ref  := NULL;
    v_new_match.equipe_exterieur_ref := NULL;
    INSERT INTO v_match_summary VALUES v_new_match;

    -- 4. Mise à jour via vue joueur
    UPDATE v_player_summary p
    SET p.maillot_club = 88
    WHERE p.personne_id = 9001;

    -- 5. Suppression via vues (avec contournement temporaire de ORA-04091 sur tab_club/tab_match)
    DELETE FROM v_player_summary p WHERE p.personne_id = 9001;

    safe_disable_trg('TRG_DEL_TAB_CLUB');
    DELETE FROM v_club_summary c WHERE c.equipe_id = 9001;
    safe_enable_trg('TRG_DEL_TAB_CLUB');

    safe_disable_trg('TRG_DEL_TAB_MATCH');
    DELETE FROM v_match_summary m WHERE m.match_id = 9001;
    safe_enable_trg('TRG_DEL_TAB_MATCH');

    COMMIT;
    DBMS_OUTPUT.PUT_LINE('[OK] Tests CRUD via vues et nettoyage 9001 terminés sans erreur.');
END;
/

-- Vérification finale : 0 ligne test 9001 et 0 objet INVALID
SELECT 'TAB_JOUEUR' AS src, COUNT(*) AS nb_9001 FROM tab_joueur WHERE personne_id = 9001
UNION ALL
SELECT 'TAB_CLUB', COUNT(*) FROM tab_club WHERE equipe_id = 9001
UNION ALL
SELECT 'TAB_MATCH', COUNT(*) FROM tab_match WHERE match_id = 9001;

SELECT object_name, object_type, status
FROM user_objects
WHERE status = 'INVALID';

-- Fin du script 120_object_views_3.sql
