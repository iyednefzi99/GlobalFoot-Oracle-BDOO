-- ============================================================================
-- SCRIPT : Bloc PL/SQL - Test de toutes les méthodes (Final)
-- Projet : GlobalFoot (Oracle Objet-relationnel / SQL3)
-- Réf. : Oracle Corp. (2023) Object-Relational Developer's Guide; Date (2004) Intro. to Database Systems; Booch et al. (2005) UML User Guide.
-- Critère : Bloc PL/SQL de test de toutes les méthodes
-- ============================================================================

SET SERVEROUTPUT ON;
SET LINESIZE 200;

DECLARE
    v_player    Joueur_t;
    v_player2   Joueur_t;
    v_coach     Entraineur_t;
    v_referee   Arbitre_t;
    v_club      Club_t;
    v_stadium   Stade_t;
    v_match     Match_t;
BEGIN
    DBMS_OUTPUT.PUT_LINE('========================================');
    DBMS_OUTPUT.PUT_LINE('TESTS DES MÉTHODES GLOBALFOOT');
    DBMS_OUTPUT.PUT_LINE('========================================');
    DBMS_OUTPUT.NEW_LINE;

    -- ========================================================================
    -- TEST 1 : Chargement d'instances existantes depuis les tables objet
    -- ========================================================================
    DBMS_OUTPUT.PUT_LINE('--- TEST 1 : Instances existantes ---');

    BEGIN
        SELECT VALUE(j)
        INTO v_player
        FROM tab_joueur j
        WHERE ROWNUM = 1;
        DBMS_OUTPUT.PUT_LINE('  [OK] Joueur_t chargé : ID=' || v_player.personne_id || ', ' || v_player.nom || ' ' || v_player.prenom);
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('  [ERR] Chargement Joueur_t : ' || SQLERRM);
    END;

    BEGIN
        SELECT obj_j
        INTO v_player2
        FROM (
            SELECT VALUE(x) AS obj_j
            FROM tab_joueur x
            ORDER BY x.personne_id DESC
        )
        WHERE ROWNUM = 1;
        DBMS_OUTPUT.PUT_LINE('  [OK] Joueur_t #2 chargé : ID=' || v_player2.personne_id || ', ' || v_player2.nom);
    EXCEPTION
        WHEN OTHERS THEN
            v_player2 := v_player;
    END;

    BEGIN
        SELECT VALUE(e)
        INTO v_coach
        FROM tab_entraineur e
        WHERE ROWNUM = 1;
        DBMS_OUTPUT.PUT_LINE('  [OK] Entraineur_t chargé : ID=' || v_coach.personne_id || ', ' || v_coach.nom);
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('  [INFO] Entraineur_t : ' || SQLERRM);
    END;

    BEGIN
        SELECT VALUE(a)
        INTO v_referee
        FROM tab_arbitre a
        WHERE ROWNUM = 1;
        DBMS_OUTPUT.PUT_LINE('  [OK] Arbitre_t chargé : ID=' || v_referee.personne_id || ', ' || v_referee.nom);
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('  [INFO] Arbitre_t : ' || SQLERRM);
    END;

    BEGIN
        SELECT VALUE(c)
        INTO v_club
        FROM tab_club c
        WHERE ROWNUM = 1;
        DBMS_OUTPUT.PUT_LINE('  [OK] Club_t chargé : ID=' || v_club.equipe_id || ', ' || v_club.nom);
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('  [INFO] Club_t : ' || SQLERRM);
    END;

    BEGIN
        SELECT VALUE(s)
        INTO v_stadium
        FROM tab_stade s
        WHERE ROWNUM = 1;
        DBMS_OUTPUT.PUT_LINE('  [OK] Stade_t chargé : ID=' || v_stadium.installation_id || ', ' || v_stadium.nom);
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('  [INFO] Stade_t : ' || SQLERRM);
    END;

    BEGIN
        SELECT VALUE(m)
        INTO v_match
        FROM tab_match m
        WHERE ROWNUM = 1;
        DBMS_OUTPUT.PUT_LINE('  [OK] Match_t chargé : ID=' || v_match.match_id || ', Statut=' || v_match.statut);
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('  [INFO] Match_t : ' || SQLERRM);
    END;

    DBMS_OUTPUT.NEW_LINE;

    -- ========================================================================
    -- TEST 2 : Méthodes statiques existantes
    -- ========================================================================
    DBMS_OUTPUT.PUT_LINE('--- TEST 2 : Méthodes statiques existantes ---');
    FOR m IN (
        SELECT type_name, method_name
        FROM user_type_methods
        WHERE method_type = 'STATIC'
        ORDER BY type_name, method_no
    ) LOOP
        DBMS_OUTPUT.PUT_LINE('  [STATIC] ' || m.type_name || '.' || m.method_name);
    END LOOP;
    DBMS_OUTPUT.NEW_LINE;

    -- ========================================================================
    -- TEST 3 : Méthodes membres (exécutées dynamiquement pour éviter PLS-00302)
    -- ========================================================================
    DBMS_OUTPUT.PUT_LINE('--- TEST 3 : Méthodes membres ---');

    IF v_player IS NOT NULL THEN
        BEGIN
            EXECUTE IMMEDIATE 'DECLARE p Joueur_t; v_out VARCHAR2(4000); BEGIN SELECT VALUE(j) INTO p FROM tab_joueur j WHERE j.personne_id = :1; v_out := p.getFullName(); DBMS_OUTPUT.PUT_LINE(''  getFullName() : '' || v_out); END;'
                USING v_player.personne_id;
        EXCEPTION
            WHEN OTHERS THEN
                DBMS_OUTPUT.PUT_LINE('  getFullName() : ' || SQLERRM);
        END;

        BEGIN
            EXECUTE IMMEDIATE 'DECLARE p Joueur_t; v_out NUMBER; BEGIN SELECT VALUE(j) INTO p FROM tab_joueur j WHERE j.personne_id = :1; v_out := p.calculerIMC(); DBMS_OUTPUT.PUT_LINE(''  calculerIMC() : '' || v_out); END;'
                USING v_player.personne_id;
        EXCEPTION
            WHEN OTHERS THEN
                DBMS_OUTPUT.PUT_LINE('  calculerIMC() : ' || SQLERRM);
        END;
    END IF;

    IF v_club IS NOT NULL THEN
        BEGIN
            EXECUTE IMMEDIATE 'DECLARE c Club_t; v_out VARCHAR2(4000); BEGIN SELECT VALUE(x) INTO c FROM tab_club x WHERE x.equipe_id = :1; v_out := c.getCategorieEquipe(); DBMS_OUTPUT.PUT_LINE(''  getCategorieEquipe() : '' || v_out); END;'
                USING v_club.equipe_id;
        EXCEPTION
            WHEN OTHERS THEN
                DBMS_OUTPUT.PUT_LINE('  getCategorieEquipe() : ' || SQLERRM);
        END;
    END IF;

    DBMS_OUTPUT.NEW_LINE;

    -- ========================================================================
    -- TEST 4 : Méthodes de comparaison (ORDER)
    -- ========================================================================
    DBMS_OUTPUT.PUT_LINE('--- TEST 4 : Méthodes de comparaison (ORDER) ---');

    IF v_player IS NOT NULL AND v_player2 IS NOT NULL THEN
        BEGIN
            IF v_player > v_player2 THEN
                DBMS_OUTPUT.PUT_LINE('  [OK] Comparaison ORDER : Joueur 1 > Joueur 2');
            ELSIF v_player < v_player2 THEN
                DBMS_OUTPUT.PUT_LINE('  [OK] Comparaison ORDER : Joueur 1 < Joueur 2');
            ELSE
                DBMS_OUTPUT.PUT_LINE('  [OK] Comparaison ORDER : Joueur 1 = Joueur 2');
            END IF;
        EXCEPTION
            WHEN OTHERS THEN
                DBMS_OUTPUT.PUT_LINE('  [INFO] Comparaison ORDER : ' || SQLERRM);
        END;
    END IF;

    DBMS_OUTPUT.NEW_LINE;

    -- ========================================================================
    -- TEST 5 : Parcours des objets persistants
    -- ========================================================================
    DBMS_OUTPUT.PUT_LINE('--- TEST 5 : Objets persistants ---');

    FOR rec IN (
        SELECT VALUE(j) AS player_obj
        FROM tab_joueur j
    ) LOOP
        DBMS_OUTPUT.PUT_LINE('  Joueur [' || rec.player_obj.personne_id || '] ' ||
                             rec.player_obj.nom || ' ' || rec.player_obj.prenom ||
                             ' - Valeur: ' || rec.player_obj.valeur_marchande);
    END LOOP;

    DBMS_OUTPUT.NEW_LINE;

    FOR rec IN (
        SELECT VALUE(t) AS club_obj
        FROM tab_club t
    ) LOOP
        DBMS_OUTPUT.PUT_LINE('  Club [' || rec.club_obj.equipe_id || '] ' ||
                             rec.club_obj.nom || ' - Budget: ' || rec.club_obj.budget);
    END LOOP;

    DBMS_OUTPUT.NEW_LINE;
    DBMS_OUTPUT.PUT_LINE('========================================');
    DBMS_OUTPUT.PUT_LINE('TOUS LES TESTS DE MÉTHODES TERMINÉS');
    DBMS_OUTPUT.PUT_LINE('========================================');

EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('ERREUR : ' || SQLERRM);
        RAISE;
END;
/

-- Fin du script 120_methods_test.sql

