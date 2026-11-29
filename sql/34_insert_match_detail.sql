-- ============================================================================
-- Réf. : Oracle Corp. (2023) Object-Relational Developer's Guide; Date (2004) Intro. to Database Systems; Booch et al. (2005) UML User Guide.
-- SCRIPT : INSERT — Package 5 : Match Detail (Données réelles 2026)
-- Projet : GlobalFoot
-- Sources : whoscored.com
-- Dépendance : Requiert tab_match, tab_equipe, tab_joueur, tab_assistant_arbitrage
-- ============================================================================

SET SERVEROUTPUT ON;

INSERT INTO tab_match_detail
SELECT src.obj
FROM (
    -- 1. Match 1 : Real Madrid (DOMICILE)
    SELECT MatchDetail_t(
        1,
        (SELECT REF(m) FROM tab_match m WHERE m.match_id = 1 AND ROWNUM = 1),
        (SELECT REF(eq) FROM tab_equipe eq WHERE eq.nom = 'Real Madrid' AND ROWNUM = 1),
        'DOMICILE', 2, 0,
        (SELECT REF(j) FROM tab_joueur j WHERE ROWNUM = 1),
        (SELECT REF(j) FROM tab_joueur j WHERE ROWNUM = 1),
        (SELECT REF(aa) FROM tab_assistant_arbitrage aa WHERE ROWNUM = 1),
        NULL,
        (SELECT REF(j) FROM tab_joueur j WHERE ROWNUM = 1),
        2, 0
    ) AS obj FROM dual
    UNION ALL
    -- 2. Match 1 : Paris Saint-Germain (EXTERIEUR)
    SELECT MatchDetail_t(
        2,
        (SELECT REF(m) FROM tab_match m WHERE m.match_id = 1 AND ROWNUM = 1),
        (SELECT REF(eq) FROM tab_equipe eq WHERE eq.nom = 'Paris Saint-Germain' AND ROWNUM = 1),
        'EXTERIEUR', 0, 0,
        (SELECT REF(j) FROM tab_joueur j WHERE ROWNUM = 1),
        (SELECT REF(j) FROM tab_joueur j WHERE ROWNUM = 1),
        (SELECT REF(aa) FROM tab_assistant_arbitrage aa WHERE ROWNUM = 1),
        NULL,
        NULL,
        0, 0
    ) FROM dual
    UNION ALL
    -- 3. Match 2 : FC Barcelone (DOMICILE)
    SELECT MatchDetail_t(
        3,
        (SELECT REF(m) FROM tab_match m WHERE m.match_id = 2 AND ROWNUM = 1),
        (SELECT REF(eq) FROM tab_equipe eq WHERE eq.nom = 'FC Barcelone' AND ROWNUM = 1),
        'DOMICILE', 1, 0,
        (SELECT REF(j) FROM tab_joueur j WHERE ROWNUM = 1),
        (SELECT REF(j) FROM tab_joueur j WHERE ROWNUM = 1),
        (SELECT REF(aa) FROM tab_assistant_arbitrage aa WHERE ROWNUM = 1),
        NULL,
        (SELECT REF(j) FROM tab_joueur j WHERE ROWNUM = 1),
        1, 0
    ) FROM dual
    UNION ALL
    -- 4. Match 2 : Atlético Madrid (EXTERIEUR)
    SELECT MatchDetail_t(
        4,
        (SELECT REF(m) FROM tab_match m WHERE m.match_id = 2 AND ROWNUM = 1),
        (SELECT REF(eq) FROM tab_equipe eq WHERE eq.nom LIKE '%Atlético%' AND ROWNUM = 1),
        'EXTERIEUR', 1, 0,
        (SELECT REF(j) FROM tab_joueur j WHERE ROWNUM = 1),
        (SELECT REF(j) FROM tab_joueur j WHERE ROWNUM = 1),
        (SELECT REF(aa) FROM tab_assistant_arbitrage aa WHERE ROWNUM = 1),
        NULL,
        NULL,
        0, 0
    ) FROM dual
    UNION ALL
    -- 5. Match 3 : Manchester City (DOMICILE)
    SELECT MatchDetail_t(
        5,
        (SELECT REF(m) FROM tab_match m WHERE m.match_id = 3 AND ROWNUM = 1),
        (SELECT REF(eq) FROM tab_equipe eq WHERE eq.nom = 'Manchester City' AND ROWNUM = 1),
        'DOMICILE', 3, 1,
        (SELECT REF(j) FROM tab_joueur j WHERE ROWNUM = 1),
        (SELECT REF(j) FROM tab_joueur j WHERE ROWNUM = 1),
        (SELECT REF(aa) FROM tab_assistant_arbitrage aa WHERE ROWNUM = 1),
        NULL,
        (SELECT REF(j) FROM tab_joueur j WHERE ROWNUM = 1),
        3, 1
    ) FROM dual
    UNION ALL
    -- 6. Match 3 : Liverpool (EXTERIEUR)
    SELECT MatchDetail_t(
        6,
        (SELECT REF(m) FROM tab_match m WHERE m.match_id = 3 AND ROWNUM = 1),
        (SELECT REF(eq) FROM tab_equipe eq WHERE eq.nom = 'Liverpool' AND ROWNUM = 1),
        'EXTERIEUR', 2, 0,
        (SELECT REF(j) FROM tab_joueur j WHERE ROWNUM = 1),
        (SELECT REF(j) FROM tab_joueur j WHERE ROWNUM = 1),
        (SELECT REF(aa) FROM tab_assistant_arbitrage aa WHERE ROWNUM = 1),
        NULL,
        NULL,
        2, 0
    ) FROM dual
) src
WHERE NOT EXISTS (
    SELECT 1
    FROM tab_match_detail dst
    WHERE dst.detail_id = src.obj.detail_id
);

COMMIT;

-- Fin du script 34_insert_match_detail.sql