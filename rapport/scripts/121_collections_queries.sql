-- ============================================================================
-- SCRIPT : Collections imbriquées - TABLE() et CURSOR (Corrigé)
-- Projet : GlobalFoot (Oracle Objet-relationnel / SQL3)
-- Réf. : Oracle Corp. (2023) Object-Relational Developer's Guide; Date (2004) Intro. to Database Systems; Booch et al. (2005) UML User Guide.
-- Critère : Collections imbriquées, requêtes de désemboîtement et CURSOR
-- ============================================================================

SET SERVEROUTPUT ON;
SET LINESIZE 200;
SET PAGESIZE 100;

-- ============================================================================
-- 1. Requêtes de désemboîtement avec TABLE() sur collections imbriquées
-- ============================================================================

-- 1a. Désemboîtement de l'historique des maillots d'un joueur spécifique
SELECT
    j.personne_id,
    j.nom,
    j.prenom,
    h.saison,
    h.numero_maillot,
    h.equipe_nom
FROM tab_joueur j,
    TABLE(j.jersey_history) h
WHERE j.personne_id = 1;

-- 1b. Désemboîtement de tous les maillots de tous les joueurs
SELECT
    j.personne_id,
    j.nom,
    j.prenom,
    h.saison,
    h.numero_maillot,
    h.equipe_nom
FROM tab_joueur j,
    TABLE(j.jersey_history) h;

-- 1c. Désemboîtement avec filtre sur la saison
SELECT
    j.personne_id,
    j.nom,
    j.prenom,
    h.saison,
    h.numero_maillot
FROM tab_joueur j,
    TABLE(j.jersey_history) h
WHERE h.saison = '2026-2027';

-- ============================================================================
-- 2. Requêtes avec CURSOR pour les collections
-- ============================================================================

-- 2a. Bloc PL/SQL avec CURSOR pour parcourir les joueurs et leur historique de maillots
DECLARE
    CURSOR c_players IS
        SELECT j.personne_id, j.nom, j.prenom, j.jersey_history
        FROM tab_joueur j
        WHERE j.club_employeur_ref.equipe_id = 2;

    v_player_id      tab_joueur.personne_id%TYPE;
    v_nom            tab_joueur.nom%TYPE;
    v_prenom         tab_joueur.prenom%TYPE;
    v_jersey_history jersey_history_tab_t;

    CURSOR c_jersey_history (p_history jersey_history_tab_t) IS
        SELECT h.saison, h.numero_maillot, h.equipe_nom
        FROM TABLE(p_history) h;

    v_season_year    VARCHAR2(50);
    v_numero_maillot NUMBER;
    v_equipe_nom     VARCHAR2(150);
BEGIN
    DBMS_OUTPUT.PUT_LINE('=== HISTORIQUE DES MAILLOTS PAR JOUEUR (CURSOR) ===');
    DBMS_OUTPUT.NEW_LINE;

    OPEN c_players;
    LOOP
        FETCH c_players INTO v_player_id, v_nom, v_prenom, v_jersey_history;
        EXIT WHEN c_players%NOTFOUND;

        DBMS_OUTPUT.PUT_LINE('Joueur : ' || v_nom || ' ' || v_prenom || ' (ID: ' || v_player_id || ')');

        IF v_jersey_history IS NOT NULL AND v_jersey_history.COUNT > 0 THEN
            OPEN c_jersey_history(v_jersey_history);
            LOOP
                FETCH c_jersey_history INTO v_season_year, v_numero_maillot, v_equipe_nom;
                EXIT WHEN c_jersey_history%NOTFOUND;
                DBMS_OUTPUT.PUT_LINE('  Saison: ' || v_season_year || ' | Maillot #' || v_numero_maillot || ' | Équipe: ' || v_equipe_nom);
            END LOOP;
            CLOSE c_jersey_history;
        ELSE
            DBMS_OUTPUT.PUT_LINE('  Aucun historique de maillot.');
        END IF;

        DBMS_OUTPUT.NEW_LINE;
    END LOOP;
    CLOSE c_players;

    DBMS_OUTPUT.PUT_LINE('=== FIN DU PARCOURS ===');
END;
/

-- 2b. CURSOR imbriqué pour les matchs et leurs événements
DECLARE
    CURSOR c_matches IS
        SELECT m.match_id, m.buts_domicile, m.buts_exterieur
        FROM tab_match m
        WHERE m.statut = 'TERMINE';

    CURSOR c_events (p_match_id NUMBER) IS
        SELECT g.evenement_id, g.minute, TREAT(VALUE(g) AS But_t).description_but
        FROM tab_but g
        WHERE DEREF(g.match_ref).match_id = p_match_id;

    v_match_id   tab_match.match_id%TYPE;
    v_home_score tab_match.buts_domicile%TYPE;
    v_away_score tab_match.buts_exterieur%TYPE;
    v_event_id   tab_evenement_jeu.evenement_id%TYPE;
    v_event_time tab_evenement_jeu.minute%TYPE;
    v_desc       VARCHAR2(500);
BEGIN
    DBMS_OUTPUT.PUT_LINE('=== BUTS PAR MATCH (CURSOR IMBRIQUÉ) ===');
    DBMS_OUTPUT.NEW_LINE;

    OPEN c_matches;
    LOOP
        FETCH c_matches INTO v_match_id, v_home_score, v_away_score;
        EXIT WHEN c_matches%NOTFOUND;

        DBMS_OUTPUT.PUT_LINE('Match ' || v_match_id || ' : ' || v_home_score || '-' || v_away_score);

        OPEN c_events(v_match_id);
        LOOP
            FETCH c_events INTO v_event_id, v_event_time, v_desc;
            EXIT WHEN c_events%NOTFOUND;
            DBMS_OUTPUT.PUT_LINE('  But à la ' || v_event_time || 'ème minute : ' || v_desc);
        END LOOP;
        CLOSE c_events;

        DBMS_OUTPUT.NEW_LINE;
    END LOOP;
    CLOSE c_matches;

    DBMS_OUTPUT.PUT_LINE('=== FIN ===');
END;
/

-- ============================================================================
-- 3. Requêtes sur les collections de références (joueur_ref_tab_t)
-- ============================================================================

-- 3a. Exemple de requête sur une collection de références joueurs construite dynamiquement
SELECT
    j.personne_id,
    j.nom,
    j.prenom
FROM tab_joueur j
WHERE REF(j) IN (
    SELECT VALUE(r)
    FROM TABLE(
        CAST(MULTISET(
            SELECT REF(j2)
            FROM tab_joueur j2
            WHERE j2.personne_id IN (1, 2, 3)
        ) AS joueur_ref_tab_t)
    ) r
);

-- ============================================================================
-- 4. Opérations sur collections (COUNT, EXISTS, EXTEND, TRIM, DELETE)
-- ============================================================================

DECLARE
    v_history jersey_history_tab_t := jersey_history_tab_t();
BEGIN
    -- Extension de la collection
    v_history.EXTEND;
    v_history(1) := jersey_info_t('2024-2025', 7, 'Club A');

    v_history.EXTEND;
    v_history(2) := jersey_info_t('2025-2026', 10, 'Club B');

    DBMS_OUTPUT.PUT_LINE('Nombre de maillots dans l''historique : ' || v_history.COUNT);

    -- Vérification d'existence
    IF v_history.EXISTS(1) THEN
        DBMS_OUTPUT.PUT_LINE('Maillot saison 1 : ' || v_history(1).saison || ' - #' || v_history(1).numero_maillot);
    END IF;

    -- Suppression d'un élément
    v_history.DELETE(2);
    DBMS_OUTPUT.PUT_LINE('Après DELETE(2) : COUNT = ' || v_history.COUNT);

    -- Ré-extension
    v_history.EXTEND;
    v_history(3) := jersey_info_t('2026-2027', 7, 'Club C');
    DBMS_OUTPUT.PUT_LINE('Après EXTEND : COUNT = ' || v_history.COUNT || ', LAST = ' || v_history.LAST);

    -- Parcours complet de FIRST à LAST en testant EXISTS
    IF v_history.FIRST IS NOT NULL THEN
        FOR i IN v_history.FIRST..v_history.LAST LOOP
            IF v_history.EXISTS(i) THEN
                DBMS_OUTPUT.PUT_LINE('Maillot ' || i || ': ' || v_history(i).saison || ' - #' || v_history(i).numero_maillot);
            END IF;
        END LOOP;
    END IF;

    -- Réduction de la fin de collection avec TRIM
    v_history.TRIM(1);
    DBMS_OUTPUT.PUT_LINE('Après TRIM(1) : COUNT = ' || v_history.COUNT);
END;
/

-- Fin du script 121_collections_queries.sql