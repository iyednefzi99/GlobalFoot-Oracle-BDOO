-- ============================================================================
-- Réf. : Oracle Corp. (2023) Object-Relational Developer's Guide; Date (2004) Intro. to Database Systems; Booch et al. (2005) UML User Guide.
-- SCRIPT : INSERT — Package 1 : Confédération (Données réelles FIFA)
-- Projet : GlobalFoot
-- Sources : uefa.com, cafonline.com, conmebol.com, the-afc.com, concacaf.com, oceaniafootball.com
-- ============================================================================
-- Sources données : https://cafonline.com, https://concacaf.com, https://conmebol.com, https://oceaniafootball.com, https://the-afc.com, https://uefa.com

SET SERVEROUTPUT ON;

INSERT INTO tab_confederation VALUES (
    Confederation_t(
        1, 'Union des Associations Européennes de Football', 'Nyon, Suisse', 1954,
        'Aleksander Čeferin', 'https://uefa.com', 4500000000.00, 1,
        1, 'UEFA', 'Europe', 1954, 'Nyon', 55, 'Ligue des Champions UEFA', 1.00
    )
);

INSERT INTO tab_confederation VALUES (
    Confederation_t(
        2, 'Confederación Sudamericana de Fútbol', 'Luque, Paraguay', 1916,
        'Alejandro Domínguez', 'https://conmebol.com', 500000000.00, 1,
        2, 'CONMEBOL', 'Amérique du Sud', 1916, 'Luque', 10, 'Copa Libertadores', 0.95
    )
);

INSERT INTO tab_confederation VALUES (
    Confederation_t(
        3, 'Confédération Africaine de Football', 'Le Caire, Égypte', 1957,
        'Patrice Motsepe', 'https://cafonline.com', 150000000.00, 1,
        3, 'CAF', 'Afrique', 1957, 'Le Caire', 54, 'Coupe d''Afrique des Nations', 0.80
    )
);

INSERT INTO tab_confederation VALUES (
    Confederation_t(
        4, 'Confédération Asiatique de Football', 'Kuala Lumpur, Malaisie', 1954,
        'Salman Bin Ibrahim Al-Khalifa', 'https://the-afc.com', 250000000.00, 1,
        4, 'AFC', 'Asie', 1954, 'Kuala Lumpur', 47, 'Ligue des Champions AFC', 0.85
    )
);

INSERT INTO tab_confederation VALUES (
    Confederation_t(
        5, 'Confédération de l''Amérique du Nord, Centrale et Caraïbe', 'Miami, États-Unis', 1961,
        'Victor Montagliani', 'https://concacaf.com', 180000000.00, 1,
        5, 'CONCACAF', 'Amérique du Nord', 1961, 'Miami', 41, 'Ligue des Champions de la CONCACAF', 0.82
    )
);

INSERT INTO tab_confederation VALUES (
    Confederation_t(
        6, 'Confédération d''Océanie de Football', 'Auckland, Nouvelle-Zélande', 1966,
        'Lambert Maltock', 'https://oceaniafootball.com', 30000000.00, 1,
        6, 'OFC', 'Océanie', 1966, 'Auckland', 11, 'Ligue des Champions de l''OFC', 0.70
    )
);

COMMIT;

-- Fin du script 01_insert_confederation.sql