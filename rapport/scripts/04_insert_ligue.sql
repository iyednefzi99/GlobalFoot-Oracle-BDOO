-- ============================================================================
-- Réf. : Oracle Corp. (2023) Object-Relational Developer's Guide; Date (2004) Intro. to Database Systems; Booch et al. (2005) UML User Guide.
-- SCRIPT : INSERT — Package 1 : Ligue (15 championnats réels 2026-2027)
-- Projet : GlobalFoot
-- Sources : ligue1.fr, laliga.com, premierleague.com, bundesliga.com, seriea.it
-- Dépendance : tab_association_nationale
-- ============================================================================
-- Sources données : https://bundesliga.com, https://cbf.com.br, https://efl.com, https://jleague.co, https://kleague.com, https://laliga.com, https://legab.it, https://legaseriea.it, https://ligamx.net, https://ligue1.fr, https://ligue2.fr, https://mlssoccer.com, https://premierleague.com

SET SERVEROUTPUT ON;

-- Nettoyage préalable pour éviter les doublons
DELETE FROM tab_ligue;

-- 1. Europe - Ligue 1 (France)
INSERT INTO tab_ligue VALUES (
    Ligue_t(
        201, 'Ligue de Football Professionnel', 'Paris, France', 1944,
        'Vincent Labrune', 'https://ligue1.fr', 800000000.00, 1,
        1, 'L1', 'Ligue 1 McDonald''s', 1, 18, 'Championnat à points - 18 équipes',
        'McDonald''s', 800000000.00, '2026-2027',
        (SELECT REF(a) FROM tab_association_nationale a WHERE a.code_fifa = 'FRA')
    )
);

-- 2. La Liga (Espagne)
INSERT INTO tab_ligue VALUES (
    Ligue_t(
        202, 'Liga Nacional de Fútbol Profesional', 'Madrid, Espagne', 1984,
        'Javier Tebas', 'https://laliga.com', 1500000000.00, 1,
        2, 'LALIGA EA SPORTS', 'La Liga', 1, 20, 'Championnat à points - 20 équipes',
        'EA Sports', 1500000000.00, '2026-2027',
        (SELECT REF(a) FROM tab_association_nationale a WHERE a.code_fifa = 'ESP')
    )
);

-- 3. Premier League (Angleterre)
INSERT INTO tab_ligue VALUES (
    Ligue_t(
        203, 'The Football Association Premier League', 'Londres, Angleterre', 1992,
        'Richard Masters', 'https://premierleague.com', 2000000000.00, 1,
        3, 'PL', 'Premier League', 1, 20, 'Championnat à points - 20 équipes',
        'Premier League', 2000000000.00, '2026-2027',
        (SELECT REF(a) FROM tab_association_nationale a WHERE a.code_fifa = 'ENG')
    )
);

-- 4. Bundesliga (Allemagne)
INSERT INTO tab_ligue VALUES (
    Ligue_t(
        204, 'Deutsche Fußball Liga', 'Francfort, Allemagne', 1963,
        'Hans-Joachim Watzke', 'https://bundesliga.com', 1200000000.00, 1,
        4, 'BL', 'Bundesliga', 1, 18, 'Championnat à points - 18 équipes',
        'Bundesliga', 1200000000.00, '2026-2027',
        (SELECT REF(a) FROM tab_association_nationale a WHERE a.code_fifa = 'GER')
    )
);

-- 5. Serie A (Italie)
INSERT INTO tab_ligue VALUES (
    Ligue_t(
        205, 'Lega Nazionale Professionisti Serie A', 'Milan, Italie', 1946,
        'Ezio Simonelli', 'https://legaseriea.it', 1000000000.00, 1,
        5, 'SA', 'Serie A Enilive', 1, 20, 'Championnat à points - 20 équipes',
        'Enilive', 1000000000.00, '2026-2027',
        (SELECT REF(a) FROM tab_association_nationale a WHERE a.code_fifa = 'ITA')
    )
);

-- 6. Ligue 2 (France)
INSERT INTO tab_ligue VALUES (
    Ligue_t(
        206, 'LFP - Ligue 2', 'Paris, France', 1933,
        'Vincent Labrune', 'https://ligue2.fr', 100000000.00, 1,
        6, 'L2', 'Ligue 2 BKT', 2, 18, 'Championnat à points - 18 équipes',
        'BKT', 100000000.00, '2026-2027',
        (SELECT REF(a) FROM tab_association_nationale a WHERE a.code_fifa = 'FRA')
    )
);

-- 7. Segunda División (Espagne)
INSERT INTO tab_ligue VALUES (
    Ligue_t(
        207, 'LaLiga Segunda División', 'Madrid, Espagne', 1929,
        'Javier Tebas', 'https://laliga.com', 80000000.00, 1,
        7, 'S2', 'La Liga HyperMotion', 2, 22, 'Championnat à points - 22 équipes',
        'HyperMotion', 80000000.00, '2026-2027',
        (SELECT REF(a) FROM tab_association_nationale a WHERE a.code_fifa = 'ESP')
    )
);

-- 8. 2. Bundesliga (Allemagne)
INSERT INTO tab_ligue VALUES (
    Ligue_t(
        208, 'DFL - 2. Bundesliga', 'Francfort, Allemagne', 1974,
        'Hans-Joachim Watzke', 'https://bundesliga.com', 50000000.00, 1,
        8, 'BL2', '2. Bundesliga', 2, 18, 'Championnat à points - 18 équipes',
        '2. Bundesliga', 50000000.00, '2026-2027',
        (SELECT REF(a) FROM tab_association_nationale a WHERE a.code_fifa = 'GER')
    )
);

-- 9. Serie B (Italie)
INSERT INTO tab_ligue VALUES (
    Ligue_t(
        209, 'Lega Nazionale Professionisti B', 'Milan, Italie', 1929,
        'Paolo Bedin', 'https://legab.it', 30000000.00, 1,
        9, 'SB', 'Serie B BKT', 2, 20, 'Championnat à points - 20 équipes',
        'BKT', 30000000.00, '2026-2027',
        (SELECT REF(a) FROM tab_association_nationale a WHERE a.code_fifa = 'ITA')
    )
);

-- 10. Championship (Angleterre)
INSERT INTO tab_ligue VALUES (
    Ligue_t(
        210, 'English Football League', 'Preston, Angleterre', 1888,
        'Rick Parry', 'https://efl.com', 100000000.00, 1,
        10, 'CH', 'Sky Bet Championship', 2, 24, 'Championnat à points - 24 équipes',
        'Sky Bet', 100000000.00, '2026-2027',
        (SELECT REF(a) FROM tab_association_nationale a WHERE a.code_fifa = 'ENG')
    )
);

-- 11. Série A (Brésil)
INSERT INTO tab_ligue VALUES (
    Ligue_t(
        211, 'CBF - Brasileirão Série A', 'Rio de Janeiro, Brésil', 1959,
        'Ednaldo Rodrigues', 'https://cbf.com.br', 200000000.00, 1,
        11, 'BRA1', 'Campeonato Brasileiro Série A', 1, 20, 'Championnat à points - 20 équipes',
        'Betano', 200000000.00, '2026',
        (SELECT REF(a) FROM tab_association_nationale a WHERE a.code_fifa = 'BRA')
    )
);

-- 12. Liga MX (Mexique)
INSERT INTO tab_ligue VALUES (
    Ligue_t(
        212, 'Liga MX Femenil y Varonil', 'Toluca, Mexique', 1943,
        'Mikel Arriola', 'https://ligamx.net', 300000000.00, 1,
        12, 'LMX', 'Liga MX', 1, 18, 'Championnat - 18 équipes (Ouverture/Clôture)',
        'BBVA', 300000000.00, '2026-2027',
        (SELECT REF(a) FROM tab_association_nationale a WHERE a.code_fifa = 'MEX')
    )
);

-- 13. MLS (États-Unis)
INSERT INTO tab_ligue VALUES (
    Ligue_t(
        213, 'Major League Soccer LLC', 'New York, États-Unis', 1993,
        'Don Garber', 'https://mlssoccer.com', 500000000.00, 1,
        13, 'MLS', 'Major League Soccer', 1, 29, 'Championnat à points - 29 équipes',
        'Apple TV', 500000000.00, '2026',
        (SELECT REF(a) FROM tab_association_nationale a WHERE a.code_fifa = 'USA')
    )
);

-- 14. J1 League (Japon)
INSERT INTO tab_ligue VALUES (
    Ligue_t(
        214, 'Japan Professional Football League', 'Tokyo, Japon', 1992,
        'Yoshikazu Nonomura', 'https://jleague.co', 100000000.00, 1,
        14, 'J1', 'J1 League', 1, 20, 'Championnat à points - 20 équipes',
        'Meiji Yasuda', 100000000.00, '2026',
        (SELECT REF(a) FROM tab_association_nationale a WHERE a.code_fifa = 'JPN')
    )
);

-- 15. K League 1 (Corée du Sud)
INSERT INTO tab_ligue VALUES (
    Ligue_t(
        215, 'Korea Professional Football League', 'Séoul, Corée du Sud', 1983,
        'Kwon Oh-gap', 'https://kleague.com', 80000000.00, 1,
        15, 'K1', 'K League 1', 1, 12, 'Championnat à points - 12 équipes',
        'Hana Bank', 80000000.00, '2026',
        (SELECT REF(a) FROM tab_association_nationale a WHERE a.code_fifa = 'KOR')
    )
);

COMMIT;

-- Fin du script 04_insert_ligue.sql