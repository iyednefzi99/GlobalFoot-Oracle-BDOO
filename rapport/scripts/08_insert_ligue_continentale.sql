-- ============================================================================
-- Réf. : Oracle Corp. (2023) Object-Relational Developer's Guide; Date (2004) Intro. to Database Systems; Booch et al. (2005) UML User Guide.
-- SCRIPT : INSERT — Package 1 : Ligue Continentale (Données réelles)
-- Projet : GlobalFoot
-- Sources : uefa.com, conmebol.com, cafonline.com, the-afc.com
-- ============================================================================

SET SERVEROUTPUT ON;

-- Nettoyage préalable pour éviter les doublons
-- Sources données : https://cafonline.com, https://conmebol.com, https://the-afc.com, https://uefa.com
DELETE FROM tab_ligue_continentale;

-- 1. Ligue des Champions UEFA
INSERT INTO tab_ligue_continentale VALUES (
    LigueContinentale_t(
        601, 'UEFA Champions League', 'Nyon, Suisse', 1955,
        'Aleksander Čeferin', 'https://uefa.com', 3500000000.00, 1,
        1, 'Ligue des Champions UEFA', 1955, 36, 'Phase de ligue + élimination directe',
        3500000000.00, 200000000.00,
        (SELECT REF(c) FROM tab_confederation c WHERE c.code_abbr = 'UEFA')
    )
);

-- 2. Copa Libertadores (CONMEBOL)
INSERT INTO tab_ligue_continentale VALUES (
    LigueContinentale_t(
        602, 'CONMEBOL Libertadores', 'Luque, Paraguay', 1960,
        'Alejandro Domínguez', 'https://conmebol.com', 200000000.00, 1,
        2, 'Copa Libertadores', 1960, 47, 'Phase de groupes + élimination directe',
        200000000.00, 18000000.00,
        (SELECT REF(c) FROM tab_confederation c WHERE c.code_abbr = 'CONMEBOL')
    )
);

-- 3. Ligue des Champions CAF
INSERT INTO tab_ligue_continentale VALUES (
    LigueContinentale_t(
        603, 'TotalEnergies CAF Champions League', 'Le Caire, Égypte', 1964,
        'Patrice Motsepe', 'https://cafonline.com', 50000000.00, 1,
        3, 'Ligue des Champions CAF', 1964, 16, 'Phase de groupes + quarts à finale',
        50000000.00, 4000000.00,
        (SELECT REF(c) FROM tab_confederation c WHERE c.code_abbr = 'CAF')
    )
);

-- 4. Ligue des Champions Élite AFC
INSERT INTO tab_ligue_continentale VALUES (
    LigueContinentale_t(
        604, 'AFC Champions League Elite', 'Kuala Lumpur, Malaisie', 1967,
        'Salman Bin Ibrahim Al-Khalifa', 'https://the-afc.com', 80000000.00, 1,
        4, 'Ligue des Champions AFC', 1967, 24, 'Phase de ligue + phase finale',
        80000000.00, 12000000.00,
        (SELECT REF(c) FROM tab_confederation c WHERE c.code_abbr = 'AFC')
    )
);

COMMIT;

-- Fin du script 08_insert_ligue_continentale.sql