-- ============================================================================
-- Réf. : Oracle Corp. (2023) Object-Relational Developer's Guide; Date (2004) Intro. to Database Systems; Booch et al. (2005) UML User Guide.
-- SCRIPT : INSERT — Package 2 : Boutique Officielle (Données réelles)
-- Projet : GlobalFoot
-- Sources : realmadrid.com, fcbarcelona.com, psg.fr
-- Dépendance : Requiert tab_ville (club_ref lié ultérieurement)
-- ============================================================================
-- Sources données : https://shop.realmadrid.com, https://store.fcbarcelona.com, https://store.psg.fr

SET SERVEROUTPUT ON;

-- Nettoyage préalable pour éviter les doublons
DELETE FROM tab_boutique_officielle;

-- 1. Boutique Officielle Real Madrid (Madrid)
INSERT INTO tab_boutique_officielle VALUES (
    BoutiqueOfficielle_t(
        401, 'Boutique Officielle Real Madrid - Bernabéu', 300,
        (SELECT REF(v) FROM tab_ville v WHERE v.nom = 'Madrid'),
        'Avenida de Concha Espina 1', DATE '2000-01-01', 'Real Madrid CF', 'B', 600, 2023,
        '40.4531° N, 3.6881° W',
        1, NULL, 'https://shop.realmadrid.com', DATE '2000-01-01',
        50000000.00, 50, 'Maillots, Écharpes, Casquettes, Ballons, Accessoires'
    )
);

-- 2. Boutique Officielle FC Barcelone (Barcelone)
INSERT INTO tab_boutique_officielle VALUES (
    BoutiqueOfficielle_t(
        402, 'Barça Store Spotify Camp Nou', 400,
        (SELECT REF(v) FROM tab_ville v WHERE v.nom = 'Barcelone'),
        'Carrer d''Aristides Maillol', DATE '2005-01-01', 'FC Barcelona', 'B', 600, 2023,
        '41.3809° N, 2.1228° E',
        2, NULL, 'https://store.fcbarcelona.com', DATE '2005-01-01',
        40000000.00, 40, 'Maillots, Écharpes, Casquettes, Ballons, Accessoires'
    )
);

-- 3. Boutique Officielle PSG (Paris)
INSERT INTO tab_boutique_officielle VALUES (
    BoutiqueOfficielle_t(
        403, 'PSG Megastore Parc des Princes', 250,
        (SELECT REF(v) FROM tab_ville v WHERE v.nom = 'Paris'),
        '24 Rue du Commandant Guilbaud', DATE '2010-01-01', 'Paris Saint-Germain FC', 'B', 600, 2022,
        '48.8414° N, 2.2530° E',
        3, NULL, 'https://store.psg.fr', DATE '2010-01-01',
        35000000.00, 30, 'Maillots, Écharpes, Casquettes, Ballons, Accessoires'
    )
);

COMMIT;

-- Fin du script 13_insert_boutique_officielle.sql