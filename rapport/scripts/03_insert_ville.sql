-- ============================================================================
-- Réf. : Oracle Corp. (2023) Object-Relational Developer's Guide; Date (2004) Intro. to Database Systems; Booch et al. (2005) UML User Guide.
-- SCRIPT : INSERT — Package 1 : Ville (30 villes réelles)
-- Projet : GlobalFoot
-- Sources : worldpopulationreview.com, geonames.org
-- Dépendance : tab_association_nationale
-- ============================================================================

SET SERVEROUTPUT ON;

-- Nettoyage préalable pour éviter les doublons (ORA-00001)
DELETE FROM tab_ville;

-- Europe
INSERT INTO tab_ville VALUES (
    Ville_t(
        1, 'Paris', (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'FRA'),
        '75000', 2100000, 'Europe/Paris', 1, 'Aéroport Charles de Gaulle'
    )
);

INSERT INTO tab_ville VALUES (
    Ville_t(
        2, 'Madrid', (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'ESP'),
        '28000', 3300000, 'Europe/Madrid', 1, 'Aéroport Adolfo Suárez Madrid-Barajas'
    )
);

INSERT INTO tab_ville VALUES (
    Ville_t(
        3, 'Barcelone', (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'ESP'),
        '08000', 1660000, 'Europe/Madrid', 0, 'Aéroport El Prat'
    )
);

INSERT INTO tab_ville VALUES (
    Ville_t(
        4, 'Londres', (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'ENG'),
        'SW1', 8900000, 'Europe/London', 1, 'Aéroport Heathrow'
    )
);

INSERT INTO tab_ville VALUES (
    Ville_t(
        5, 'Munich', (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'GER'),
        '80331', 1488000, 'Europe/Berlin', 0, 'Aéroport Franz Josef Strauss'
    )
);

INSERT INTO tab_ville VALUES (
    Ville_t(
        6, 'Turin', (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'ITA'),
        '10100', 870000, 'Europe/Rome', 0, 'Aéroport Sandro Pertini'
    )
);

INSERT INTO tab_ville VALUES (
    Ville_t(
        7, 'Milan', (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'ITA'),
        '20100', 1350000, 'Europe/Rome', 0, 'Aéroport Malpensa'
    )
);

INSERT INTO tab_ville VALUES (
    Ville_t(
        8, 'Amsterdam', (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'NED'),
        '1000', 870000, 'Europe/Amsterdam', 0, 'Aéroport Schiphol'
    )
);

INSERT INTO tab_ville VALUES (
    Ville_t(
        9, 'Lisbonne', (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'POR'),
        '1000', 500000, 'Europe/Lisbon', 1, 'Aéroport Humberto Delgado'
    )
);

INSERT INTO tab_ville VALUES (
    Ville_t(
        10, 'Bruxelles', (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'BEL'),
        '1000', 1800000, 'Europe/Brussels', 1, 'Aéroport de Bruxelles-National'
    )
);

-- Amérique du Sud
INSERT INTO tab_ville VALUES (
    Ville_t(
        11, 'Rio de Janeiro', (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'BRA'),
        '20000', 6700000, 'America/Sao_Paulo', 0, 'Aéroport Galeão'
    )
);

INSERT INTO tab_ville VALUES (
    Ville_t(
        12, 'Buenos Aires', (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'ARG'),
        'C1000', 3000000, 'America/Argentina/Buenos_Aires', 1, 'Aéroport Ezeiza'
    )
);

INSERT INTO tab_ville VALUES (
    Ville_t(
        13, 'Montevideo', (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'URU'),
        '11000', 1300000, 'America/Montevideo', 1, 'Aéroport de Carrasco'
    )
);

INSERT INTO tab_ville VALUES (
    Ville_t(
        14, 'Bogota', (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'COL'),
        '110000', 7000000, 'America/Bogota', 1, 'Aéroport El Dorado'
    )
);

-- Afrique
INSERT INTO tab_ville VALUES (
    Ville_t(
        15, 'Dakar', (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'SEN'),
        '10000', 3200000, 'Africa/Dakar', 1, 'Aéroport Léopold Sédar Senghor'
    )
);

INSERT INTO tab_ville VALUES (
    Ville_t(
        16, 'Yaoundé', (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'CMR'),
        '10000', 2800000, 'Africa/Douala', 1, 'Aéroport de Yaoundé Nsimalen'
    )
);

INSERT INTO tab_ville VALUES (
    Ville_t(
        17, 'Casablanca', (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'MAR'),
        '20000', 3700000, 'Africa/Casablanca', 0, 'Aéroport Mohammed V'
    )
);

INSERT INTO tab_ville VALUES (
    Ville_t(
        18, 'Lagos', (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'NGA'),
        '100000', 21000000, 'Africa/Lagos', 0, 'Aéroport Murtala Muhammed'
    )
);

-- Asie
INSERT INTO tab_ville VALUES (
    Ville_t(
        19, 'Tokyo', (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'JPN'),
        '100-0001', 14000000, 'Asia/Tokyo', 1, 'Aéroport de Haneda'
    )
);

INSERT INTO tab_ville VALUES (
    Ville_t(
        20, 'Séoul', (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'KOR'),
        '04500', 9900000, 'Asia/Seoul', 1, 'Aéroport d''Incheon'
    )
);

INSERT INTO tab_ville VALUES (
    Ville_t(
        21, 'Téhéran', (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'IRN'),
        '14000', 8700000, 'Asia/Tehran', 1, 'Aéroport Imam Khomeini'
    )
);

-- Océanie
INSERT INTO tab_ville VALUES (
    Ville_t(
        22, 'Auckland', (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'NZL'),
        '1010', 1400000, 'Pacific/Auckland', 1, 'Aéroport d''Auckland'
    )
);

INSERT INTO tab_ville VALUES (
    Ville_t(
        23, 'Sydney', (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'AUS'),
        '2000', 5300000, 'Australia/Sydney', 1, 'Aéroport Kingsford Smith'
    )
);

-- Amérique du Nord
INSERT INTO tab_ville VALUES (
    Ville_t(
        24, 'New York', (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'USA'),
        '10001', 8300000, 'America/New_York', 1, 'Aéroport JFK'
    )
);

INSERT INTO tab_ville VALUES (
    Ville_t(
        25, 'Mexico', (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'MEX'),
        '01000', 9200000, 'America/Mexico_City', 1, 'Aéroport de Mexico'
    )
);

INSERT INTO tab_ville VALUES (
    Ville_t(
        26, 'Toronto', (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'CAN'),
        'M5H', 2700000, 'America/Toronto', 0, 'Aéroport Pearson'
    )
);

-- Villes complémentaires (rattachées aux fédérations déjà créées)
INSERT INTO tab_ville VALUES (
    Ville_t(
        27, 'Los Angeles', (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'USA'),
        '90001', 3900000, 'America/Los_Angeles', 0, 'Aéroport LAX'
    )
);

INSERT INTO tab_ville VALUES (
    Ville_t(
        28, 'Vancouver', (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'CAN'),
        'V5K', 675000, 'America/Vancouver', 0, 'Aéroport international de Vancouver'
    )
);

INSERT INTO tab_ville VALUES (
    Ville_t(
        29, 'Rabat', (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'MAR'),
        '10000', 580000, 'Africa/Casablanca', 1, 'Aéroport Rabat-Salé'
    )
);

INSERT INTO tab_ville VALUES (
    Ville_t(
        30, 'Abuja', (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'NGA'),
        '900001', 1200000, 'Africa/Lagos', 1, 'Aéroport Nnamdi Azikiwe'
    )
);

COMMIT;

-- Fin du script 03_insert_ville.sql