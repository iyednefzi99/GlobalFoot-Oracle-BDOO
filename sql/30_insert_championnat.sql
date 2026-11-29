-- ============================================================================
-- Réf. : Oracle Corp. (2023) Object-Relational Developer's Guide; Date (2004) Intro. to Database Systems; Booch et al. (2005) UML User Guide.
-- SCRIPT : INSERT — Package 5 : Championnat (Données réelles 2026-2027)
-- Projet : GlobalFoot
-- Sources : ligue1.fr, laliga.com, premierleague.com, bundesliga.com, seriea.it
-- Dépendance : Requiert tab_confederation, tab_association_nationale, tab_equipe
-- ============================================================================

SET SERVEROUTPUT ON;

INSERT INTO tab_championnat
SELECT src.obj
FROM (
    -- 1. Ligue 1 (France)
    SELECT Championnat_t(
        1, 'Ligue 1 McDonald''s', '2026-2027', 'Championnat à points', 'Masculin',
        (SELECT REF(c) FROM tab_confederation c WHERE c.code_abbr = 'UEFA'),
        (SELECT REF(a) FROM tab_association_nationale a WHERE a.code_fifa = 'FRA'),
        'Championnat à 18 équipes', 18, 2, 2, 2, 'McDonald''s', 800000000, 50000000,
        NULL, NULL, 1, DATE '2026-08-01', DATE '2027-05-31',
        'L1', 1, 3, 1, 0,
        0, 0,
        5, 3,
        DATE '2026-06-01', DATE '2026-08-31', DATE '2027-01-01', DATE '2027-01-31'
    ) AS obj FROM dual
    UNION ALL
    -- 2. La Liga (Espagne)
    SELECT Championnat_t(
        2, 'La Liga EA SPORTS', '2026-2027', 'Championnat à points', 'Masculin',
        (SELECT REF(c) FROM tab_confederation c WHERE c.code_abbr = 'UEFA'),
        (SELECT REF(a) FROM tab_association_nationale a WHERE a.code_fifa = 'ESP'),
        'Championnat à 20 équipes', 20, 3, 3, 3, 'EA Sports', 1500000000, 100000000,
        NULL, NULL, 1, DATE '2026-08-01', DATE '2027-05-31',
        'LL', 1, 3, 1, 0,
        0, 0,
        5, 3,
        DATE '2026-06-01', DATE '2026-08-31', DATE '2027-01-01', DATE '2027-01-31'
    ) FROM dual
    UNION ALL
    -- 3. Premier League (Angleterre)
    SELECT Championnat_t(
        3, 'Premier League', '2026-2027', 'Championnat à points', 'Masculin',
        (SELECT REF(c) FROM tab_confederation c WHERE c.code_abbr = 'UEFA'),
        (SELECT REF(a) FROM tab_association_nationale a WHERE a.code_fifa = 'ENG'),
        'Championnat à 20 équipes', 20, 3, 3, 3, 'Premier League', 2000000000, 150000000,
        NULL, NULL, 1, DATE '2026-08-01', DATE '2027-05-31',
        'PL', 1, 3, 1, 0,
        0, 0,
        5, 3,
        DATE '2026-06-01', DATE '2026-08-31', DATE '2027-01-01', DATE '2027-01-31'
    ) FROM dual
    UNION ALL
    -- 4. Bundesliga (Allemagne)
    SELECT Championnat_t(
        4, 'Bundesliga', '2026-2027', 'Championnat à points', 'Masculin',
        (SELECT REF(c) FROM tab_confederation c WHERE c.code_abbr = 'UEFA'),
        (SELECT REF(a) FROM tab_association_nationale a WHERE a.code_fifa = 'GER'),
        'Championnat à 18 équipes', 18, 2, 2, 2, 'Bundesliga', 1200000000, 100000000,
        NULL, NULL, 1, DATE '2026-08-01', DATE '2027-05-31',
        'BL', 1, 3, 1, 0,
        0, 0,
        5, 3,
        DATE '2026-06-01', DATE '2026-08-31', DATE '2027-01-01', DATE '2027-01-31'
    ) FROM dual
    UNION ALL
    -- 5. Serie A (Italie)
    SELECT Championnat_t(
        5, 'Serie A Enilive', '2026-2027', 'Championnat à points', 'Masculin',
        (SELECT REF(c) FROM tab_confederation c WHERE c.code_abbr = 'UEFA'),
        (SELECT REF(a) FROM tab_association_nationale a WHERE a.code_fifa = 'ITA'),
        'Championnat à 20 équipes', 20, 3, 3, 3, 'Enilive', 1000000000, 100000000,
        NULL, NULL, 1, DATE '2026-08-01', DATE '2027-05-31',
        'SA', 1, 3, 1, 0,
        0, 0,
        5, 3,
        DATE '2026-06-01', DATE '2026-08-31', DATE '2027-01-01', DATE '2027-01-31'
    ) FROM dual
) src
WHERE NOT EXISTS (
    SELECT 1
    FROM tab_championnat dst
    WHERE dst.competition_id = src.obj.competition_id
);

COMMIT;

-- Fin du script 30_insert_championnat.sql