-- ============================================================================
-- Réf. : Oracle Corp. (2023) Object-Relational Developer's Guide; Date (2004) Intro. to Database Systems; Booch et al. (2005) UML User Guide.
-- SCRIPT : INSERT — Package 2 : Zone VIP (Données réelles)
-- Projet : GlobalFoot
-- Sources : realmadrid.com, fcbarcelona.com, psg.fr, manutd.com
-- Dépendance : Requiert tab_ville et tab_stade
-- ============================================================================

SET SERVEROUTPUT ON;

-- Nettoyage préalable pour éviter les doublons
DELETE FROM tab_zone_vip;

-- 1. Loge Présidentielle Santiago Bernabéu (Madrid)
INSERT INTO tab_zone_vip VALUES (
    ZoneVIP_t(
        601, 'Loge Présidentielle Santiago Bernabéu', 50,
        (SELECT REF(v) FROM tab_ville v WHERE v.nom = 'Madrid'),
        'Tribune Ouest, Santiago Bernabéu', DATE '2000-01-01', 'Real Madrid CF', 'A', 600, 2023,
        '40.4530° N, 3.6885° W',
        1, (SELECT REF(s) FROM tab_stade s WHERE s.nom = 'Santiago Bernabéu'),
        'Loge', 50000.00, 'Traiteur, Parking, Accès vestiaires, Rencontres joueurs', 1
    )
);

-- 2. Salon VIP Camp Nou (Barcelone)
INSERT INTO tab_zone_vip VALUES (
    ZoneVIP_t(
        602, 'Salon VIP Spotify Camp Nou', 100,
        (SELECT REF(v) FROM tab_ville v WHERE v.nom = 'Barcelone'),
        'Tribune Principale, Camp Nou', DATE '2005-01-01', 'FC Barcelona', 'A', 600, 2026,
        '41.3812° N, 2.1232° E',
        2, (SELECT REF(s) FROM tab_stade s WHERE s.nom = 'Camp Nou'),
        'Salon', 30000.00, 'Traiteur, Parking, Accès vestiaires', 1
    )
);

-- 3. Espace Corporate Parc des Princes (Paris)
INSERT INTO tab_zone_vip VALUES (
    ZoneVIP_t(
        603, 'Espace Corporate Parc des Princes', 200,
        (SELECT REF(v) FROM tab_ville v WHERE v.nom = 'Paris'),
        'Tribune Borelli, Parc des Princes', DATE '2014-01-01', 'Paris Saint-Germain FC', 'A', 600, 2023,
        '48.8414° N, 2.2527° E',
        3, (SELECT REF(s) FROM tab_stade s WHERE s.nom = 'Parc des Princes'),
        'Espace corporate', 40000.00, 'Traiteur, Parking, Accès vestiaires, Salle de réunion', 1
    )
);

-- 4. Loge Royal Old Trafford (Londres dans tab_ville)
INSERT INTO tab_zone_vip VALUES (
    ZoneVIP_t(
        604, 'Loge Royal Old Trafford', 60,
        (SELECT REF(v) FROM tab_ville v WHERE v.nom = 'Londres'),
        'Sir Bobby Charlton Stand, Old Trafford', DATE '2006-01-01', 'Manchester United FC', 'A', 600, 2006,
        '53.4632° N, 2.2915° W',
        4, (SELECT REF(s) FROM tab_stade s WHERE s.nom = 'Old Trafford'),
        'Loge', 45000.00, 'Traiteur, Parking, Accès vestiaires', 1
    )
);

COMMIT;

-- Fin du script 15_insert_zone_vip.sql