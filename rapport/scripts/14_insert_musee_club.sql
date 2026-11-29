-- ============================================================================
-- Réf. : Oracle Corp. (2023) Object-Relational Developer's Guide; Date (2004) Intro. to Database Systems; Booch et al. (2005) UML User Guide.
-- SCRIPT : INSERT — Package 2 : Musée du Club (Données réelles)
-- Projet : GlobalFoot
-- Sources : realmadrid.com, fcbarcelona.com, psg.fr
-- Dépendance : Requiert tab_ville (club_ref lié ultérieurement)
-- ============================================================================

SET SERVEROUTPUT ON;

-- Nettoyage préalable pour éviter les doublons
DELETE FROM tab_musee_club;

-- 1. Musée du Real Madrid - Santiago Bernabéu (Madrid)
INSERT INTO tab_musee_club VALUES (
    MuseeClub_t(
        501, 'Musée du Real Madrid - Santiago Bernabéu', 500,
        (SELECT REF(v) FROM tab_ville v WHERE v.nom = 'Madrid'),
        'Avenida de Concha Espina 1', DATE '2000-01-01', 'Real Madrid CF', 'B', 500, 2023,
        '40.4532° N, 3.6884° W',
        1, NULL, DATE '2000-01-01', 80, 500, 25.00, 500000
    )
);

-- 2. Musée du FC Barcelone - Camp Nou (Barcelone)
INSERT INTO tab_musee_club VALUES (
    MuseeClub_t(
        502, 'FC Barcelona Museum - Spotify Camp Nou', 400,
        (SELECT REF(v) FROM tab_ville v WHERE v.nom = 'Barcelone'),
        'Carrer d''Aristides Maillol', DATE '1984-09-24', 'FC Barcelona', 'B', 500, 2023,
        '41.3808° N, 2.1229° E',
        2, NULL, DATE '1984-09-24', 70, 400, 28.00, 400000
    )
);

-- 3. PSG Stadium Tour & Musée (Paris)
INSERT INTO tab_musee_club VALUES (
    MuseeClub_t(
        503, 'Musée du Paris Saint-Germain - Parc des Princes', 200,
        (SELECT REF(v) FROM tab_ville v WHERE v.nom = 'Paris'),
        '24 Rue du Commandant Guilbaud', DATE '2010-01-01', 'Paris Saint-Germain FC', 'B', 500, 2022,
        '48.8416° N, 2.2531° E',
        3, NULL, DATE '2010-01-01', 30, 200, 20.00, 200000
    )
);

COMMIT;

-- Fin du script 14_insert_musee_club.sql