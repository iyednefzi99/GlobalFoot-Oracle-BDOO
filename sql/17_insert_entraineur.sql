-- ============================================================================
-- Réf. : Oracle Corp. (2023) Object-Relational Developer's Guide; Date (2004) Intro. to Database Systems; Booch et al. (2005) UML User Guide.
-- SCRIPT : INSERT — Package 3 : Entraîneur (8 entraîneurs réels 2026)
-- Projet : GlobalFoot
-- Sources : transfermarkt.com, sites officiels des clubs
-- Dépendance : tab_association_nationale
-- ============================================================================

SET SERVEROUTPUT ON;

-- Nettoyage préalable pour éviter les doublons
DELETE FROM tab_entraineur;

-- 1. Carlo Ancelotti (Real Madrid, Italie)
INSERT INTO tab_entraineur VALUES (
    Entraineur_t(
        101, 'Carlo', 'Ancelotti', DATE '1959-06-01',
        (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'ITA'),
        'FIFA222222', 'LIC222222', 'Italien, Espagnol, Anglais',
        '+34622222222', 'Agent E', '+34622222223', 11000000,
        'Passeport IT', 'Valide', 1, 'O-', 0,
        jersey_history_tab_t(),
        'UEFA Pro', 'Entraîneur Principal', 'UEFA Pro', 'Offensif', '4-3-3',
        DATE '2027-06-30', 5000000, 'AC Milan, Chelsea, PSG, Bayern Munich, Everton',
        29, 1300, 780, 290, 230, 60.00, 14, 450
    )
);

-- 2. Pep Guardiola (Manchester City, Espagne)
INSERT INTO tab_entraineur VALUES (
    Entraineur_t(
        102, 'Pep', 'Guardiola', DATE '1971-01-18',
        (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'ESP'),
        'FIFA333333', 'LIC333333', 'Espagnol, Anglais, Allemand',
        '+44711111111', 'Agent F', '+44798765432', 20000000,
        'Passeport ES', 'Valide', 1, 'B+', 0,
        jersey_history_tab_t(),
        'UEFA Pro', 'Entraîneur Principal', 'UEFA Pro', 'Possession', '4-3-3',
        DATE '2027-06-30', 10000000, 'FC Barcelone, Bayern Munich',
        39, 900, 650, 135, 115, 72.22, 16, 420
    )
);

-- 3. Didier Deschamps (Équipe de France, France)
INSERT INTO tab_entraineur VALUES (
    Entraineur_t(
        103, 'Didier', 'Deschamps', DATE '1968-10-15',
        (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'FRA'),
        'FIFA111111', 'LIC111111', 'Français, Anglais, Italien',
        '+33611111111', 'Agent D', '+33611111112', 3800000,
        'Passeport FR', 'Valide', 1, 'A+', 0,
        jersey_history_tab_t(),
        'UEFA Pro', 'Sélectionneur', 'UEFA Pro', 'Équilibré', '4-2-3-1',
        DATE '2026-07-31', 1500000, 'AS Monaco, Juventus, Olympique de Marseille',
        12, 600, 340, 135, 125, 56.67, 12, 310
    )
);

-- 4. Hansi Flick (FC Barcelone, Allemagne)
INSERT INTO tab_entraineur VALUES (
    Entraineur_t(
        104, 'Hansi', 'Flick', DATE '1965-02-24',
        (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'GER'),
        'FIFA444444', 'LIC444444', 'Allemand, Anglais, Espagnol',
        '+34644444444', 'Agent G', '+34698765432', 6000000,
        'Passeport DE', 'Valide', 1, 'A-', 0,
        jersey_history_tab_t(),
        'UEFA Pro', 'Entraîneur Principal', 'UEFA Pro', 'Pressing haut', '4-2-3-1',
        DATE '2027-06-30', 3000000, 'TSG Hoffenheim, Bayern Munich, Allemagne',
        8, 350, 220, 65, 65, 62.86, 13, 190
    )
);

-- 5. Xabi Alonso (Bayer Leverkusen, Espagne)
INSERT INTO tab_entraineur VALUES (
    Entraineur_t(
        105, 'Xabi', 'Alonso', DATE '1981-11-25',
        (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'ESP'),
        'FIFA555555', 'LIC555555', 'Espagnol, Anglais, Allemand',
        '+49712345678', 'Agent H', '+49798765432', 5000000,
        'Passeport ES', 'Valide', 1, 'B-', 0,
        jersey_history_tab_t(),
        'UEFA Pro', 'Entraîneur Principal', 'UEFA Pro', 'Offensif', '3-4-3',
        DATE '2027-06-30', 4000000, 'Real Sociedad B',
        3, 210, 125, 45, 40, 59.52, 11, 140
    )
);

-- 6. Mikel Arteta (Arsenal, Espagne)
INSERT INTO tab_entraineur VALUES (
    Entraineur_t(
        106, 'Mikel', 'Arteta', DATE '1982-03-26',
        (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'ESP'),
        'FIFA666666', 'LIC666666', 'Espagnol, Anglais, Français',
        '+44712345678', 'Agent I', '+44798765432', 9500000,
        'Passeport ES', 'Valide', 1, 'A-', 0,
        jersey_history_tab_t(),
        'UEFA Pro', 'Entraîneur Principal', 'UEFA Pro', 'Possession', '4-3-3',
        DATE '2027-06-30', 4500000, 'Manchester City (Adjoint)',
        3, 280, 168, 48, 64, 60.00, 14, 210
    )
);

-- 7. Maurizio Sarri (Lazio, Italie)
INSERT INTO tab_entraineur VALUES (
    Entraineur_t(
        107, 'Maurizio', 'Sarri', DATE '1959-01-10',
        (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'ITA'),
        'FIFA777777', 'LIC777777', 'Italien, Anglais',
        '+39712345678', 'Agent J', '+39798765432', 3500000,
        'Passeport IT', 'Valide', 1, 'B+', 0,
        jersey_history_tab_t(),
        'UEFA Pro', 'Entraîneur Principal', 'UEFA Pro', 'Sarriball', '4-3-3',
        DATE '2026-06-30', 1000000, 'Empoli, Napoli, Chelsea, Juventus',
        2, 850, 445, 205, 200, 52.35, 10, 320
    )
);

-- 8. Jorge Jesus (Al-Hilal, Portugal)
INSERT INTO tab_entraineur VALUES (
    Entraineur_t(
        108, 'Jorge', 'Jesus', DATE '1954-07-24',
        (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'POR'),
        'FIFA888888', 'LIC888888', 'Portugais, Espagnol',
        '+966712345678', 'Agent K', '+966798765432', 10000000,
        'Passeport PT', 'Valide', 1, 'A+', 0,
        jersey_history_tab_t(),
        'UEFA Pro', 'Entraîneur Principal', 'UEFA Pro', 'Offensif', '4-2-3-1',
        DATE '2026-06-30', 2000000, 'Benfica, Sporting CP, Flamengo, Fenerbahçe',
        24, 920, 580, 175, 165, 63.04, 12, 340
    )
);

COMMIT;

-- Fin du script 17_insert_entraineur.sql