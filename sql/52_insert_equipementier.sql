-- ============================================================================
-- Réf. : Oracle Corp. (2023) Object-Relational Developer's Guide; Date (2004) Intro. to Database Systems; Booch et al. (2005) UML User Guide.
-- SCRIPT : INSERT — Package 8 : Équipementier (Données réelles 2026)
-- Projet : GlobalFoot
-- Sources : adidas.com, nike.com, puma.com
-- ============================================================================

SET SERVEROUTPUT ON;

INSERT INTO tab_equipementier
SELECT src.obj
FROM (
    SELECT Equipementier_t(
        1, 'Adidas', 'Allemagne', DATE '2023-07-01', DATE '2027-06-30',
        80000000, 1, 1, 0
    ) AS obj FROM dual
    UNION ALL
    SELECT Equipementier_t(
        2, 'Nike', 'États-Unis', DATE '2024-01-01', DATE '2026-12-31',
        70000000, 1, 0, 1
    ) AS obj FROM dual
    UNION ALL
    SELECT Equipementier_t(
        3, 'Puma', 'Allemagne', DATE '2024-01-01', DATE '2026-12-31',
        50000000, 1, 1, 0
    ) AS obj FROM dual
    UNION ALL
    SELECT Equipementier_t(
        4, 'Macron', 'Italie', DATE '2024-07-01', DATE '2027-06-30',
        25000000, 1, 1, 0
    ) AS obj FROM dual
    UNION ALL
    SELECT Equipementier_t(
        5, 'Joma', 'Espagne', DATE '2024-07-01', DATE '2026-12-31',
        20000000, 1, 1, 0
    ) AS obj FROM dual
    UNION ALL
    SELECT Equipementier_t(
        6, 'Hummel', 'Danemark', DATE '2024-07-01', DATE '2026-12-31',
        15000000, 1, 1, 0
    ) AS obj FROM dual
) src
WHERE NOT EXISTS (
    SELECT 1
    FROM tab_equipementier dst
    WHERE dst.equipementier_id = src.obj.equipementier_id
);

COMMIT;

-- Fin du script 52_insert_equipementier.sql
SELECT equipementier_id, nom, pays_origine, valeur_contrat, fournit_maillot, fournit_entrainement, fournit_voyage
FROM tab_equipementier
ORDER BY equipementier_id;