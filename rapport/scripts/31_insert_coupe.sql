-- ============================================================================
-- Réf. : Oracle Corp. (2023) Object-Relational Developer's Guide; Date (2004) Intro. to Database Systems; Booch et al. (2005) UML User Guide.
-- SCRIPT : INSERT — Package 5 : Coupe (Données réelles)
-- Projet : GlobalFoot
-- Sources : fff.fr, rfef.es
-- Dépendance : Requiert tab_confederation, tab_association_nationale, tab_equipe, tab_stade
-- ============================================================================

SET SERVEROUTPUT ON;

INSERT INTO tab_coupe
SELECT src.obj
FROM (
    -- 1. Coupe de France
    SELECT Coupe_t(
        4, 'Coupe de France', '2026-2027', 'Élimination directe', 'Masculin',
        (SELECT REF(c) FROM tab_confederation c WHERE c.code_abbr = 'UEFA'),
        (SELECT REF(a) FROM tab_association_nationale a WHERE a.code_fifa = 'FRA'),
        'Coupe nationale à élimination directe', 64, 0, 0, 1, 'Emirates', 50000000, 2000000,
        NULL, NULL, 1, DATE '2026-11-01', DATE '2027-05-30',
        0, 1, 0, 1, 0, 1, 0, 7,
        (SELECT REF(s) FROM tab_stade s WHERE s.nom = 'Stade de France'),
        'Trophée Coupe de France', NULL, DATE '2027-05-30', 1, 1
    ) AS obj FROM dual
    UNION ALL
    -- 2. Coupe d'Espagne (Copa del Rey)
    SELECT Coupe_t(
        5, 'Copa del Rey', '2026-2027', 'Élimination directe', 'Masculin',
        (SELECT REF(c) FROM tab_confederation c WHERE c.code_abbr = 'UEFA'),
        (SELECT REF(a) FROM tab_association_nationale a WHERE a.code_fifa = 'ESP'),
        'Coupe nationale à élimination directe', 64, 0, 0, 1, 'Copa del Rey', 30000000, 1500000,
        NULL, NULL, 1, DATE '2026-11-01', DATE '2027-05-30',
        0, 1, 0, 1, 0, 1, 0, 7,
        NULL, 'Trophée Coupe d''Espagne', NULL, DATE '2027-05-30', 1, 1
    ) FROM dual
    UNION ALL
    -- 3. FA Cup (Angleterre)
    SELECT Coupe_t(
        6, 'FA Cup', '2026-2027', 'Élimination directe', 'Masculin',
        (SELECT REF(c) FROM tab_confederation c WHERE c.code_abbr = 'UEFA'),
        (SELECT REF(a) FROM tab_association_nationale a WHERE a.code_fifa = 'ENG'),
        'Coupe nationale à élimination directe', 736, 0, 0, 1, 'Emirates FA Cup', 20000000, 2000000,
        NULL, NULL, 1, DATE '2026-11-01', DATE '2027-05-30',
        0, 1, 0, 1, 0, 1, 0, 14,
        NULL, 'Trophée FA Cup', NULL, DATE '2027-05-30', 1, 1
    ) FROM dual
) src
WHERE NOT EXISTS (
    SELECT 1
    FROM tab_coupe dst
    WHERE dst.competition_id = src.obj.competition_id
);

COMMIT;

-- Fin du script 31_insert_coupe.sql