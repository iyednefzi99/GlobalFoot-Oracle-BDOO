-- ============================================================================
-- Réf. : Oracle Corp. (2023) Object-Relational Developer's Guide; Date (2004) Intro. to Database Systems; Booch et al. (2005) UML User Guide.
-- SCRIPT : INSERT — Package 3 : Arbitre (8 arbitres réels 2026)
-- Projet : GlobalFoot
-- Sources : worldreferee.com, fifa.com
-- Dépendance : tab_association_nationale
-- ============================================================================

SET SERVEROUTPUT ON;

-- Nettoyage préalable pour éviter les doublons
DELETE FROM tab_arbitre;

-- 1. Clément Turpin (France, FIFA)
INSERT INTO tab_arbitre VALUES (
    Arbitre_t(
        201, 'Clément', 'Turpin', DATE '1982-05-16',
        (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'FRA'),
        'FIFA444444', 'LIC444444', 'Français, Anglais',
        '+33644444444', 'Agent G', '+33644444445', 200000,
        'Passeport FR', 'Valide', 1, 'O+', 0,
        jersey_history_tab_t(),
        'INTERNATIONAL', 2010, 'CENTRAL', 1, 200, 50, 10, 5, 'Excellent',
        45, 20, 1, 0, 15
    )
);

-- 2. Alejandro Muñiz Ruiz (Espagne, FIFA)
INSERT INTO tab_arbitre VALUES (
    Arbitre_t(
        202, 'Alejandro', 'Muñiz Ruiz', DATE '1984-03-22',
        (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'ESP'),
        'FIFA555555', 'LIC555555', 'Espagnol, Anglais',
        '+34655555555', 'Agent H', '+34655555556', 150000,
        'Passeport ES', 'Valide', 1, 'A-', 0,
        jersey_history_tab_t(),
        'INTERNATIONAL', 2024, 'CENTRAL', 1, 150, 40, 8, 4, 'Bon',
        45, 15, 1, 0, 12
    )
);

-- 3. Michael Oliver (Angleterre, FIFA)
INSERT INTO tab_arbitre VALUES (
    Arbitre_t(
        203, 'Michael', 'Oliver', DATE '1985-02-20',
        (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'ENG'),
        'FIFA666666', 'LIC666666', 'Anglais',
        '+44766666666', 'Agent I', '+44798765432', 180000,
        'Passeport GB', 'Valide', 1, 'O-', 0,
        jersey_history_tab_t(),
        'INTERNATIONAL', 2012, 'CENTRAL', 1, 180, 45, 12, 6, 'Excellent',
        45, 18, 1, 0, 14
    )
);

-- 4. Daniele Orsato (Italie, FIFA)
INSERT INTO tab_arbitre VALUES (
    Arbitre_t(
        204, 'Daniele', 'Orsato', DATE '1975-11-23',
        (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'ITA'),
        'FIFA777777', 'LIC777777', 'Italien, Anglais',
        '+39677777777', 'Agent J', '+39798765432', 170000,
        'Passeport IT', 'Valide', 1, 'O+', 0,
        jersey_history_tab_t(),
        'INTERNATIONAL', 2010, 'CENTRAL', 1, 190, 55, 15, 8, 'Excellent',
        48, 19, 1, 0, 16
    )
);

-- 5. François Letexier (France, FIFA)
INSERT INTO tab_arbitre VALUES (
    Arbitre_t(
        205, 'François', 'Letexier', DATE '1989-04-23',
        (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'FRA'),
        'FIFA999999', 'LIC999999', 'Français, Anglais',
        '+33699999999', 'Agent K', '+33699999998', 160000,
        'Passeport FR', 'Valide', 1, 'O+', 0,
        jersey_history_tab_t(),
        'INTERNATIONAL', 2017, 'CENTRAL', 1, 120, 30, 8, 4, 'Excellent',
        45, 15, 1, 0, 10
    )
);

-- 6. Jesús Gil Manzano (Espagne, FIFA)
INSERT INTO tab_arbitre VALUES (
    Arbitre_t(
        206, 'Jesús', 'Gil Manzano', DATE '1984-02-04',
        (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'ESP'),
        'FIFA000001', 'LIC000001', 'Espagnol, Anglais',
        '+34600000001', 'Agent L', '+34699999997', 140000,
        'Passeport ES', 'Valide', 1, 'A-', 0,
        jersey_history_tab_t(),
        'INTERNATIONAL', 2014, 'CENTRAL', 1, 130, 35, 10, 5, 'Bon',
        45, 18, 1, 0, 12
    )
);

-- 7. Szymon Marciniak (Pologne, FIFA)
INSERT INTO tab_arbitre VALUES (
    Arbitre_t(
        207, 'Szymon', 'Marciniak', DATE '1981-01-07',
        (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'POL'),
        'FIFA000002', 'LIC000002', 'Polonais, Anglais, Allemand',
        '+48700000001', 'Agent M', '+48799999997', 170000,
        'Passeport PL', 'Valide', 1, 'O+', 0,
        jersey_history_tab_t(),
        'INTERNATIONAL', 2011, 'CENTRAL', 1, 170, 40, 12, 7, 'Excellent',
        46, 20, 1, 0, 14
    )
);

-- 8. Anthony Taylor (Angleterre, FIFA)
INSERT INTO tab_arbitre VALUES (
    Arbitre_t(
        208, 'Anthony', 'Taylor', DATE '1978-10-20',
        (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'ENG'),
        'FIFA000003', 'LIC000003', 'Anglais',
        '+44700000001', 'Agent N', '+44799999997', 160000,
        'Passeport GB', 'Valide', 1, 'O+', 0,
        jersey_history_tab_t(),
        'INTERNATIONAL', 2013, 'CENTRAL', 1, 160, 45, 15, 8, 'Excellent',
        48, 19, 1, 0, 13
    )
);

COMMIT;

-- Fin du script 18_insert_arbitre.sql