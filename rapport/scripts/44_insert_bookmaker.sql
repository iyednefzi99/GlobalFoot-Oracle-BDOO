-- ============================================================================
-- Réf. : Oracle Corp. (2023) Object-Relational Developer's Guide; Date (2004) Intro. to Database Systems; Booch et al. (2005) UML User Guide.
-- SCRIPT : INSERT — Package 7 : Bookmaker (Données réelles 2026)
-- Projet : GlobalFoot
-- Sources : winamax.fr, betclic.fr, unibet.fr
-- ============================================================================

SET SERVEROUTPUT ON;

INSERT INTO tab_bookmaker
SELECT src.obj
FROM (
    SELECT Bookmaker_t(
        1, 'Winamax', 'WMA', 'LIC-WMA-001', DATE '2027-12-31', 'France',
        0.10, 50000.00, 24, 5.5, 'Carte bancaire, Paypal', 1, 1, 4.5, 10, 1
    ) AS obj FROM dual
    UNION ALL
    SELECT Bookmaker_t(
        2, 'Betclic', 'BTC', 'LIC-BTC-002', DATE '2027-06-30', 'France',
        0.10, 100000.00, 48, 6.0, 'Carte bancaire, Paypal', 1, 1, 4.2, 15, 1
    ) AS obj FROM dual
    UNION ALL
    SELECT Bookmaker_t(
        3, 'Unibet', 'UNI', 'LIC-UNI-003', DATE '2028-01-31', 'France',
        0.10, 75000.00, 24, 5.0, 'Carte bancaire, Paypal', 1, 1, 4.0, 8, 1
    ) AS obj FROM dual
    UNION ALL
    SELECT Bookmaker_t(
        4, 'Bwin', 'BWIN', 'LIC-BWIN-004', DATE '2027-09-30', 'France',
        0.10, 80000.00, 48, 5.8, 'Carte bancaire, Paypal', 1, 1, 3.9, 12, 1
    ) AS obj FROM dual
    UNION ALL
    SELECT Bookmaker_t(
        5, 'PMU', 'PMU', 'LIC-PMU-005', DATE '2027-12-31', 'France',
        0.10, 60000.00, 72, 6.5, 'Carte bancaire, Paypal, Tabac', 1, 0, 3.8, 20, 1
    ) AS obj FROM dual
    UNION ALL
    SELECT Bookmaker_t(
        6, 'NetBet', 'NET', 'LIC-NET-006', DATE '2027-08-15', 'France',
        0.10, 40000.00, 48, 5.2, 'Carte bancaire, Paypal', 1, 1, 3.7, 8, 1
    ) AS obj FROM dual
) src
WHERE NOT EXISTS (
    SELECT 1
    FROM tab_bookmaker dst
    WHERE dst.bookmaker_id = src.obj.bookmaker_id
       OR dst.code_abbr = src.obj.code_abbr
);

COMMIT;

-- Fin du script 44_insert_bookmaker.sql
SELECT bookmaker_id, nom, code_abbr, mise_min, mise_max, taux_commission, est_actif
FROM tab_bookmaker
ORDER BY bookmaker_id;