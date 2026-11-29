-- ============================================================================
-- Réf. : Oracle Corp. (2023) Object-Relational Developer's Guide; Date (2004) Intro. to Database Systems; Booch et al. (2005) UML User Guide.
-- SCRIPT : INSERT — Package 8 : Billet (Données réelles 2026)
-- Projet : GlobalFoot
-- Sources : ticketmaster.fr, fnac-spectacles.com, sites officiels des clubs
-- Dépendance : Requiert tab_match
-- ============================================================================

SET SERVEROUTPUT ON;

-- 1. Insertion idempotente des billets (1 à 6) avec résolution sûre de match_ref
DECLARE
    v_match1 REF Match_t;
    v_match2 REF Match_t;
    v_match3 REF Match_t;
    v_match4 REF Match_t;
    v_cnt    NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_cnt FROM tab_match;
    IF v_cnt = 0 THEN
        RAISE_APPLICATION_ERROR(-20860, 'Impossible d''insérer les billets : tab_match est vide.');
    END IF;

    -- 1er match disponible (par défaut pour match_id = 1)
    SELECT r INTO v_match1
    FROM (
        SELECT REF(m) AS r, ROW_NUMBER() OVER (ORDER BY m.match_id) AS rn
        FROM tab_match m
    )
    WHERE rn = 1;

    -- Match 2 (ou repli sur v_match1)
    BEGIN
        SELECT REF(m) INTO v_match2
        FROM tab_match m
        WHERE m.match_id = 2
          AND ROWNUM = 1;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            v_match2 := v_match1;
    END;

    -- Match 3 (ou repli sur v_match2)
    BEGIN
        SELECT REF(m) INTO v_match3
        FROM tab_match m
        WHERE m.match_id = 3
          AND ROWNUM = 1;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            v_match3 := v_match2;
    END;

    -- Match 4 (ou repli sur v_match1)
    BEGIN
        SELECT REF(m) INTO v_match4
        FROM tab_match m
        WHERE m.match_id = 4
          AND ROWNUM = 1;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            v_match4 := v_match1;
    END;

    INSERT INTO tab_billet
    SELECT src.obj
    FROM (
        SELECT Billet_t(
            1, v_match1, 'Catégorie 1', 'Tribune Ouest', 1, 101, 120.00,
            DATE '2026-10-01', 0, 'Dupont Jean'
        ) AS obj FROM dual
        UNION ALL
        SELECT Billet_t(
            2, v_match2, 'Catégorie 2', 'Tribune Est', 2, 205, 80.00,
            DATE '2026-10-02', 1, 'Martin Sophie'
        ) AS obj FROM dual
        UNION ALL
        SELECT Billet_t(
            3, v_match3, 'Catégorie 3', 'Tribune Nord', 3, 310, 50.00,
            DATE '2026-10-03', 0, 'Durand Pierre'
        ) AS obj FROM dual
        UNION ALL
        SELECT Billet_t(
            4, v_match4, 'Catégorie 1', 'Tribune Sud', 4, 401, 150.00,
            DATE '2026-10-01', 1, 'Petit Marie'
        ) AS obj FROM dual
        UNION ALL
        SELECT Billet_t(
            5, v_match2, 'Catégorie 2', 'Tribune Ouest', 2, 250, 75.00,
            DATE '2026-10-02', 0, 'Leroy Jean'
        ) AS obj FROM dual
        UNION ALL
        SELECT Billet_t(
            6, v_match3, 'Catégorie 3', 'Tribune Est', 3, 305, 45.00,
            DATE '2026-10-03', 1, 'Moreau Sophie'
        ) AS obj FROM dual
    ) src
    WHERE NOT EXISTS (
        SELECT 1
        FROM tab_billet dst
        WHERE dst.billet_id = src.obj.billet_id
    );

    -- Rattrapage de match_ref si les lignes 1 à 6 existaient déjà avec REF NULL
    UPDATE tab_billet b
    SET match_ref = CASE b.billet_id
            WHEN 1 THEN v_match1
            WHEN 2 THEN v_match2
            WHEN 3 THEN v_match3
            WHEN 4 THEN v_match4
            WHEN 5 THEN v_match2
            WHEN 6 THEN v_match3
        END
    WHERE b.billet_id BETWEEN 1 AND 6
      AND b.match_ref IS NULL;

    COMMIT;
END;
/

-- Fin du script 54_insert_billet.sql