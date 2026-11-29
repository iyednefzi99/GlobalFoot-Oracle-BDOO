-- ============================================================================
-- Réf. : Oracle Corp. (2023) Object-Relational Developer's Guide; Date (2004) Intro. to Database Systems; Booch et al. (2005) UML User Guide.
-- SCRIPT : INSERT — Package 7 : Sponsor (Données réelles)
-- Projet : GlobalFoot
-- Sources : realmadrid.com, fcbarcelona.com, psg.fr
-- ============================================================================

SET SERVEROUTPUT ON;

INSERT INTO tab_sponsor
SELECT src.obj
FROM (
    SELECT Sponsor_t(
        1, 'Emirates', 'Transport aérien', 'Émirats Arabes Unis',
        50000000, DATE '2024-07-01', DATE '2026-06-30', 'PRINCIPAL'
    ) AS obj FROM dual
    UNION ALL
    SELECT Sponsor_t(
        2, 'Adidas', 'Équipement sportif', 'Allemagne',
        80000000, DATE '2023-07-01', DATE '2027-06-30', 'TECHNOLOGIE'
    ) AS obj FROM dual
    UNION ALL
    SELECT Sponsor_t(
        3, 'Fly Emirates', 'Transport aérien', 'Émirats Arabes Unis',
        30000000, DATE '2024-07-01', DATE '2026-06-30', 'OFFICIEL'
    ) AS obj FROM dual
    UNION ALL
    SELECT Sponsor_t(
        4, 'Nike', 'Équipement sportif', 'États-Unis',
        70000000, DATE '2024-01-01', DATE '2026-12-31', 'TECHNOLOGIE'
    ) AS obj FROM dual
    UNION ALL
    SELECT Sponsor_t(
        5, 'Qatar Airways', 'Transport aérien', 'Qatar',
        40000000, DATE '2024-07-01', DATE '2026-06-30', 'PRINCIPAL'
    ) AS obj FROM dual
    UNION ALL
    SELECT Sponsor_t(
        6, 'Booking.com', 'Voyage', 'Pays-Bas',
        25000000, DATE '2024-07-01', DATE '2026-06-30', 'OFFICIEL'
    ) AS obj FROM dual
) src
WHERE NOT EXISTS (
    SELECT 1
    FROM tab_sponsor dst
    WHERE dst.sponsor_id = src.obj.sponsor_id
);

COMMIT;

-- Fin du script 51_insert_sponsor.sql
SELECT sponsor_id, nom, secteur_activite, pays_origine, budget_annuel, type_partenariat
FROM tab_sponsor
ORDER BY sponsor_id;