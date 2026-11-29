-- ============================================================================
-- Réf. : Oracle Corp. (2023) Object-Relational Developer's Guide; Date (2004) Intro. to Database Systems; Booch et al. (2005) UML User Guide.
-- SCRIPT : INSERT — Package 5 : Statistiques Match (Données réelles 2026)
-- Projet : GlobalFoot
-- Sources : whoscored.com, fbref.com, understat.com
-- Dépendance : Requiert tab_match, tab_equipe
-- ============================================================================

SET SERVEROUTPUT ON;

-- 1. Insertion idempotente (si les lignes 1 à 6 n'existent pas encore)
INSERT INTO tab_statistiques_match
SELECT src.obj
FROM (
    SELECT StatistiquesMatch_t(
        1,
        (SELECT REF(m) FROM tab_match m WHERE m.match_id = 1 AND ROWNUM = 1),
        (SELECT REF(eq) FROM tab_equipe eq WHERE eq.nom = 'Real Madrid' AND ROWNUM = 1),
        55.0, 12, 8, 4, 2, 1, 2, 1, 3, 450, 85.5, 5, 8, 3, 2, 1, 0
    ) AS obj FROM dual UNION ALL
    SELECT StatistiquesMatch_t(
        2,
        (SELECT REF(m) FROM tab_match m WHERE m.match_id = 1 AND ROWNUM = 1),
        (SELECT REF(eq) FROM tab_equipe eq WHERE eq.nom = 'Paris Saint-Germain' AND ROWNUM = 1),
        45.0, 8, 3, 2, 4, 0, 0, 0, 0, 380, 78.0, 3, 5, 2, 1, 0, 0
    ) FROM dual UNION ALL
    SELECT StatistiquesMatch_t(
        3,
        (SELECT REF(m) FROM tab_match m WHERE m.match_id = 2 AND ROWNUM = 1),
        (SELECT REF(eq) FROM tab_equipe eq WHERE eq.nom = 'FC Barcelone' AND ROWNUM = 1),
        60.0, 10, 6, 3, 5, 1, 1, 2, 2, 420, 82.0, 4, 6, 4, 3, 2, 1
    ) FROM dual UNION ALL
    SELECT StatistiquesMatch_t(
        4,
        (SELECT REF(m) FROM tab_match m WHERE m.match_id = 2 AND ROWNUM = 1),
        (SELECT REF(eq) FROM tab_equipe eq WHERE eq.nom LIKE '%Atlético%' AND ROWNUM = 1),
        40.0, 6, 2, 1, 6, 0, 2, 1, 1, 340, 75.0, 2, 4, 1, 2, 0, 0
    ) FROM dual UNION ALL
    SELECT StatistiquesMatch_t(
        5,
        (SELECT REF(m) FROM tab_match m WHERE m.match_id = 3 AND ROWNUM = 1),
        (SELECT REF(eq) FROM tab_equipe eq WHERE eq.nom = 'Manchester City' AND ROWNUM = 1),
        58.0, 15, 9, 5, 3, 2, 1, 2, 4, 520, 88.0, 6, 10, 5, 4, 2, 1
    ) FROM dual UNION ALL
    SELECT StatistiquesMatch_t(
        6,
        (SELECT REF(m) FROM tab_match m WHERE m.match_id = 3 AND ROWNUM = 1),
        (SELECT REF(eq) FROM tab_equipe eq WHERE eq.nom = 'Liverpool' AND ROWNUM = 1),
        42.0, 9, 4, 2, 4, 1, 1, 0, 0, 410, 81.0, 3, 6, 3, 2, 1, 1
    ) FROM dual
) src
WHERE NOT EXISTS (
    SELECT 1 FROM tab_statistiques_match dst WHERE dst.stat_id = src.obj.stat_id
);

-- 2. Rattachement des REF si les lignes avaient été insérées précédemment à NULL
UPDATE tab_statistiques_match s
SET match_ref = (
        SELECT REF(m) FROM tab_match m
        WHERE m.match_id = CASE s.stat_id
            WHEN 1 THEN 1 WHEN 2 THEN 1
            WHEN 3 THEN 2 WHEN 4 THEN 2
            WHEN 5 THEN 3 WHEN 6 THEN 3
        END AND ROWNUM = 1
    ),
    equipe_ref = (
        SELECT REF(eq) FROM tab_equipe eq
        WHERE ROWNUM = 1 AND (
            (s.stat_id = 1 AND eq.nom = 'Real Madrid') OR
            (s.stat_id = 2 AND eq.nom = 'Paris Saint-Germain') OR
            (s.stat_id = 3 AND eq.nom = 'FC Barcelone') OR
            (s.stat_id = 4 AND eq.nom LIKE '%Atlético%') OR
            (s.stat_id = 5 AND eq.nom = 'Manchester City') OR
            (s.stat_id = 6 AND eq.nom = 'Liverpool')
        )
    )
WHERE s.stat_id BETWEEN 1 AND 6
  AND (s.match_ref IS NULL OR s.equipe_ref IS NULL);

COMMIT;

-- Fin du script 35_insert_statistiques_match.sql