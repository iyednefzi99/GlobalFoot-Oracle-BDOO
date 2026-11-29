-- ============================================================================
-- Réf. : Oracle Corp. (2023) Object-Relational Developer's Guide; Date (2004) Intro. to Database Systems; Booch et al. (2005) UML User Guide.
-- SCRIPT : INSERT — Package 3 : Dirigeant (Données réelles)
-- Projet : GlobalFoot
-- Sources : realmadrid.com, fcbarcelona.com, psg.fr, bvb.de
-- Dépendance : Requiert tab_association_nationale et tab_club
-- ============================================================================

SET SERVEROUTPUT ON;

-- Nettoyage préalable pour éviter les doublons
DELETE FROM tab_dirigeant;

-- 1. Florentino Pérez (Real Madrid, Président)
INSERT INTO tab_dirigeant VALUES (
    Dirigeant_t(
        601, 'Florentino', 'Pérez', DATE '1947-03-08',
        (SELECT REF(a) FROM tab_association_nationale a WHERE a.code_fifa = 'ESP'),
        'FIFADIR001', 'LICDIR001', 'Espagnol, Français, Anglais',
        '+34630000001', NULL, NULL, 0.00,
        'ESDIR001', 'Valide', 1, 'O+', 0,
        jersey_history_tab_t(),
        'PRÉSIDENT',
        (SELECT REF(c) FROM tab_club c WHERE c.nom = 'Real Madrid'),
        DATE '2000-07-15', DATE '2029-06-30', 'Électoral', 26
    )
);

-- 2. Joan Laporta (FC Barcelone, Président)
INSERT INTO tab_dirigeant VALUES (
    Dirigeant_t(
        602, 'Joan', 'Laporta', DATE '1962-06-29',
        (SELECT REF(a) FROM tab_association_nationale a WHERE a.code_fifa = 'ESP'),
        'FIFADIR002', 'LICDIR002', 'Catalan, Espagnol, Anglais, Français',
        '+34630000002', NULL, NULL, 0.00,
        'ESDIR002', 'Valide', 1, 'A+', 0,
        jersey_history_tab_t(),
        'PRÉSIDENT',
        (SELECT REF(c) FROM tab_club c WHERE c.nom = 'FC Barcelone'),
        DATE '2021-03-17', DATE '2026-06-30', 'Électoral', 12
    )
);

-- 3. Nasser Al-Khelaïfi (PSG, Président)
INSERT INTO tab_dirigeant VALUES (
    Dirigeant_t(
        603, 'Nasser', 'Al-Khelaïfi', DATE '1973-11-12',
        (SELECT REF(a) FROM tab_association_nationale a WHERE a.code_fifa = 'QAT'),
        'FIFADIR003', 'LICDIR003', 'Arabe, Français, Anglais',
        '+33630000003', NULL, NULL, 1500000.00,
        'QADIR003', 'Valide', 1, 'O-', 0,
        jersey_history_tab_t(),
        'PRÉSIDENT',
        (SELECT REF(c) FROM tab_club c WHERE c.nom = 'Paris Saint-Germain'),
        DATE '2011-06-30', DATE '2028-06-30', 'Nommé', 15
    )
);

-- 4. Hans-Joachim Watzke (Borussia Dortmund, Président)
INSERT INTO tab_dirigeant VALUES (
    Dirigeant_t(
        604, 'Hans-Joachim', 'Watzke', DATE '1959-06-21',
        (SELECT REF(a) FROM tab_association_nationale a WHERE a.code_fifa = 'GER'),
        'FIFADIR004', 'LICDIR004', 'Allemand, Anglais',
        '+49170000004', NULL, NULL, 1200000.00,
        'DEDIR004', 'Valide', 1, 'B+', 0,
        jersey_history_tab_t(),
        'PRÉSIDENT',
        (SELECT REF(c) FROM tab_club c WHERE c.nom = 'Borussia Dortmund'),
        DATE '2005-07-01', DATE '2026-11-30', 'Électoral', 21
    )
);

COMMIT;

-- Fin du script 22_insert_dirigeant.sql