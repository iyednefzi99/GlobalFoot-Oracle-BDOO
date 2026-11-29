-- ============================================================================
-- Réf. : Oracle Corp. (2023) Object-Relational Developer's Guide; Date (2004) Intro. to Database Systems; Booch et al. (2005) UML User Guide.
-- SCRIPT : INSERT — Package 5 : TypeMatch (Données réelles)
-- Projet : GlobalFoot
-- ============================================================================

SET SERVEROUTPUT ON;

INSERT INTO tab_type_match
SELECT src.obj
FROM (
    SELECT TypeMatch_t(1, 'Match de championnat', 1, 0.5, 1) AS obj FROM dual UNION ALL
    SELECT TypeMatch_t(2, 'Match de coupe', 0, 0.0, 1) FROM dual UNION ALL
    SELECT TypeMatch_t(3, 'Match amical', 0, 0.0, 0) FROM dual UNION ALL
    SELECT TypeMatch_t(4, 'Match de sélection nationale', 1, 0.0, 1) FROM dual UNION ALL
    SELECT TypeMatch_t(5, 'Match de playoffs', 1, 0.0, 1) FROM dual
) src
WHERE NOT EXISTS (
    SELECT 1
    FROM tab_type_match dst
    WHERE VALUE(dst) = src.obj
);

COMMIT;

-- Fin du script 32_insert_type_match.sql