-- ============================================================================
-- Réf. : Oracle Corp. (2023) Object-Relational Developer's Guide; Date (2004) Intro. to Database Systems; Booch et al. (2005) UML User Guide.
-- SCRIPT : INSERT — Package 7 : Grille Pari (Données réelles)
-- Projet : GlobalFoot
-- Sources : fdj.fr (Loto Foot)
-- ============================================================================

SET SERVEROUTPUT ON;

INSERT INTO tab_grille_pari
SELECT src.obj
FROM (
    SELECT GrillePari_t(
        1, 'Loto Foot 7', DATE '2026-10-15', 7, 2.00, 5000.00, 0, NULL
    ) AS obj FROM dual
    UNION ALL
    SELECT GrillePari_t(
        2, 'Loto Foot 15', DATE '2026-10-15', 15, 5.00, 50000.00, 0, NULL
    ) AS obj FROM dual
    UNION ALL
    SELECT GrillePari_t(
        3, 'Loto Foot 7', DATE '2026-10-22', 7, 2.00, 5000.00, 3, DATE '2026-10-22'
    ) AS obj FROM dual
    UNION ALL
    SELECT GrillePari_t(
        4, 'Loto Foot 15', DATE '2026-10-22', 15, 5.00, 50000.00, 0, NULL
    ) AS obj FROM dual
    UNION ALL
    SELECT GrillePari_t(
        5, 'Loto Foot 7', DATE '2026-10-29', 7, 2.00, 5000.00, 0, NULL
    ) AS obj FROM dual
) src
WHERE NOT EXISTS (
    SELECT 1
    FROM tab_grille_pari dst
    WHERE dst.grille_id = src.obj.grille_id
);

COMMIT;

-- Fin du script 48_insert_grille_pari.sql
SELECT grille_id, nom_grille, date_grille, nb_matchs, prix_participation, cagnotte, nb_gagnants
FROM tab_grille_pari
ORDER BY grille_id;