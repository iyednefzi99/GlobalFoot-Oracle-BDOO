-- ============================================================================
-- Réf. : Oracle Corp. (2023) Object-Relational Developer's Guide; Date (2004) Intro. to Database Systems; Booch et al. (2005) UML User Guide.
-- SCRIPT : INSERT — Package 5 : Classement (Données réelles 2026)
-- Projet : GlobalFoot
-- Sources : ligue1.fr, laliga.com, premierleague.com
-- Dépendance : Requiert tab_competition, tab_equipe
-- ============================================================================

SET SERVEROUTPUT ON;

-- 1. Insertion idempotente (si les lignes 1 à 7 n'existent pas encore)
INSERT INTO tab_classement
SELECT src.obj
FROM (
    SELECT Classement_t(
        1,
        (SELECT REF(c) FROM tab_competition c WHERE c.competition_id = 1 AND ROWNUM = 1),
        (SELECT REF(eq) FROM tab_equipe eq WHERE eq.nom = 'Paris Saint-Germain' AND ROWNUM = 1),
        1, 1, 0, 0, 2, 0, 3, 2, 'V', 1, 3.0, 1, 1, 0,
        'Classement standard', DATE '2026-10-15'
    ) AS obj FROM dual UNION ALL
    SELECT Classement_t(
        2,
        (SELECT REF(c) FROM tab_competition c WHERE c.competition_id = 1 AND ROWNUM = 1),
        (SELECT REF(eq) FROM tab_equipe eq WHERE eq.nom NOT IN ('Paris Saint-Germain') AND ROWNUM = 1),
        1, 0, 1, 0, 1, 1, 1, 1, 'N', 2, 1.0, 1, 0, 0,
        'Classement standard', DATE '2026-10-15'
    ) FROM dual UNION ALL
    SELECT Classement_t(
        3,
        (SELECT REF(c) FROM tab_competition c WHERE c.competition_id = 1 AND ROWNUM = 1),
        (SELECT REF(eq) FROM tab_equipe eq WHERE ROWNUM = 1),
        1, 0, 0, 1, 0, 2, 0, 0, 'D', 3, 0.0, 0, 0, 1,
        'Classement standard', DATE '2026-10-15'
    ) FROM dual UNION ALL
    SELECT Classement_t(
        4,
        (SELECT REF(c) FROM tab_competition c WHERE c.competition_id = 2 AND ROWNUM = 1),
        (SELECT REF(eq) FROM tab_equipe eq WHERE eq.nom = 'Real Madrid' AND ROWNUM = 1),
        1, 1, 0, 0, 2, 0, 3, 2, 'V', 1, 3.0, 1, 1, 0,
        'Classement standard', DATE '2026-10-15'
    ) FROM dual UNION ALL
    SELECT Classement_t(
        5,
        (SELECT REF(c) FROM tab_competition c WHERE c.competition_id = 2 AND ROWNUM = 1),
        (SELECT REF(eq) FROM tab_equipe eq WHERE eq.nom = 'FC Barcelone' AND ROWNUM = 1),
        1, 0, 1, 0, 1, 1, 1, 1, 'N', 2, 1.0, 1, 0, 0,
        'Classement standard', DATE '2026-10-15'
    ) FROM dual UNION ALL
    SELECT Classement_t(
        6,
        (SELECT REF(c) FROM tab_competition c WHERE c.competition_id = 3 AND ROWNUM = 1),
        (SELECT REF(eq) FROM tab_equipe eq WHERE eq.nom = 'Manchester City' AND ROWNUM = 1),
        1, 1, 0, 0, 3, 1, 3, 2, 'V', 1, 3.0, 1, 1, 0,
        'Classement standard', DATE '2026-10-15'
    ) FROM dual UNION ALL
    SELECT Classement_t(
        7,
        (SELECT REF(c) FROM tab_competition c WHERE c.competition_id = 3 AND ROWNUM = 1),
        (SELECT REF(eq) FROM tab_equipe eq WHERE eq.nom = 'Liverpool' AND ROWNUM = 1),
        1, 0, 0, 1, 1, 2, 0, 0, 'D', 3, 0.0, 0, 0, 1,
        'Classement standard', DATE '2026-10-15'
    ) FROM dual
) src
WHERE NOT EXISTS (
    SELECT 1 FROM tab_classement dst WHERE dst.classement_id = src.obj.classement_id
);

-- 2. Rattachement des REF si les lignes 1 à 7 existaient déjà à NULL
UPDATE tab_classement c
SET competition_ref = (
        SELECT REF(comp) FROM tab_competition comp
        WHERE comp.competition_id = CASE c.classement_id
            WHEN 1 THEN 1 WHEN 2 THEN 1 WHEN 3 THEN 1
            WHEN 4 THEN 2 WHEN 5 THEN 2
            WHEN 6 THEN 3 WHEN 7 THEN 3
        END AND ROWNUM = 1
    ),
    equipe_ref = (
        SELECT REF(eq) FROM tab_equipe eq
        WHERE ROWNUM = 1 AND (
            (c.classement_id = 1 AND eq.nom = 'Paris Saint-Germain') OR
            (c.classement_id = 2 AND eq.nom NOT IN ('Paris Saint-Germain')) OR
            (c.classement_id = 3) OR
            (c.classement_id = 4 AND eq.nom = 'Real Madrid') OR
            (c.classement_id = 5 AND eq.nom = 'FC Barcelone') OR
            (c.classement_id = 6 AND eq.nom = 'Manchester City') OR
            (c.classement_id = 7 AND eq.nom = 'Liverpool')
        )
    )
WHERE c.classement_id BETWEEN 1 AND 7
  AND (c.competition_ref IS NULL OR c.equipe_ref IS NULL);

COMMIT;

-- Fin du script 36_insert_classement.sql