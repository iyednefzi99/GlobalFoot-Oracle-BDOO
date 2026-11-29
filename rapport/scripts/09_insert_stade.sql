-- ============================================================================
-- Réf. : Oracle Corp. (2023) Object-Relational Developer's Guide; Date (2004) Intro. to Database Systems; Booch et al. (2005) UML User Guide.
-- SCRIPT : INSERT — Package 2 : Stade (Données réelles)
-- Projet : GlobalFoot
-- Sources : stadiumdb.com, sites officiels des clubs
-- Dépendance : Requiert que tab_ville soit déjà peuplé
-- ============================================================================

SET SERVEROUTPUT ON;

-- Nettoyage préalable pour éviter les doublons
DELETE FROM tab_stade;

-- 1. Stade de France (Paris)
INSERT INTO tab_stade VALUES (
    Stade_t(
        1, 'Stade de France', 80000,
        (SELECT REF(v) FROM tab_ville v WHERE v.nom = 'Paris'),
        'Saint-Denis', DATE '1998-01-28', 'Publique', 'A', 1500, 2024,
        '48.8631° N, 2.3564° E',
        'GAZON_NATUREL', 'Stade de France', 1, 50, 30, 2000, 400, 5000, 1, 1,
        NULL
    )
);

-- 2. Santiago Bernabéu (Madrid)
INSERT INTO tab_stade VALUES (
    Stade_t(
        2, 'Santiago Bernabéu', 81044,
        (SELECT REF(v) FROM tab_ville v WHERE v.nom = 'Madrid'),
        'Avenida de Concha Espina 1', DATE '1947-12-14', 'Real Madrid CF', 'A', 2000, 2023,
        '40.4530° N, 3.6883° W',
        'HYBRIDE', 'Santiago Bernabéu', 1, 80, 40, 3000, 500, 8000, 1, 1,
        NULL
    )
);

-- 3. Camp Nou (Barcelone)
INSERT INTO tab_stade VALUES (
    Stade_t(
        3, 'Camp Nou', 99354,
        (SELECT REF(v) FROM tab_ville v WHERE v.nom = 'Barcelone'),
        'Carrer d''Aristides Maillol', DATE '1957-09-24', 'FC Barcelona', 'A', 1800, 2026,
        '41.3813° N, 2.1230° E',
        'GAZON_NATUREL', 'Spotify Camp Nou', 1, 60, 35, 2500, 450, 6000, 1, 1,
        NULL
    )
);

-- 4. Allianz Arena (Munich)
INSERT INTO tab_stade VALUES (
    Stade_t(
        4, 'Allianz Arena', 75000,
        (SELECT REF(v) FROM tab_ville v WHERE v.nom = 'Munich'),
        'Werner-Heisenberg-Allee 25', DATE '2005-04-30', 'FC Bayern München AG', 'A', 2500, 2005,
        '48.2178° N, 11.6245° E',
        'HYBRIDE', 'Allianz Arena', 1, 40, 20, 1500, 350, 4000, 1, 1,
        NULL
    )
);

-- 5. Maracanã (Rio de Janeiro)
INSERT INTO tab_stade VALUES (
    Stade_t(
        5, 'Maracanã', 78838,
        (SELECT REF(v) FROM tab_ville v WHERE v.nom = 'Rio de Janeiro'),
        'Avenida Presidente Castelo Branco', DATE '1950-06-16', 'Governo do Estado do Rio de Janeiro', 'A', 1800, 2013,
        '22.9123° S, 43.2302° W',
        'GAZON_NATUREL', 'Estádio Jornalista Mário Filho', 0, 40, 20, 1500, 300, 4000, 1, 1,
        NULL
    )
);

-- 6. Parc des Princes (Paris)
INSERT INTO tab_stade VALUES (
    Stade_t(
        6, 'Parc des Princes', 47929,
        (SELECT REF(v) FROM tab_ville v WHERE v.nom = 'Paris'),
        '24 Rue du Commandant Guilbaud', DATE '1972-06-04', 'Ville de Paris', 'A', 1200, 2023,
        '48.8415° N, 2.2528° E',
        'HYBRIDE', 'Parc des Princes', 1, 30, 15, 1000, 250, 3000, 1, 1,
        NULL
    )
);

-- 7. Old Trafford (rattaché à Londres dans tab_ville)
INSERT INTO tab_stade VALUES (
    Stade_t(
        7, 'Old Trafford', 74140,
        (SELECT REF(v) FROM tab_ville v WHERE v.nom = 'Londres'),
        'Sir Matt Busby Way', DATE '1910-02-19', 'Manchester United FC', 'A', 1600, 2006,
        '53.4631° N, 2.2914° W',
        'HYBRIDE', 'Old Trafford', 1, 45, 25, 1800, 320, 4500, 1, 1,
        NULL
    )
);

-- 8. Juventus Stadium (Turin)
INSERT INTO tab_stade VALUES (
    Stade_t(
        8, 'Juventus Stadium', 41507,
        (SELECT REF(v) FROM tab_ville v WHERE v.nom = 'Turin'),
        'Corso Gaetano Scirea 50', DATE '2011-09-08', 'Juventus FC', 'A', 1400, 2011,
        '45.1096° N, 7.6413° E',
        'GAZON_NATUREL', 'Allianz Stadium', 1, 35, 18, 1200, 220, 3500, 1, 1,
        NULL
    )
);

-- 9. San Siro (Milan)
INSERT INTO tab_stade VALUES (
    Stade_t(
        9, 'Stadio Giuseppe Meazza', 75923,
        (SELECT REF(v) FROM tab_ville v WHERE v.nom = 'Milan'),
        'Piazzale Angelo Moratti', DATE '1926-09-19', 'Comune di Milano', 'A', 1400, 2022,
        '45.4781° N, 9.1240° E',
        'HYBRIDE', 'San Siro', 1, 50, 30, 2000, 380, 5000, 1, 1,
        NULL
    )
);

COMMIT;

-- Fin du script 09_insert_stade.sql