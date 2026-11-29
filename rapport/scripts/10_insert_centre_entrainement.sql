-- ============================================================================
-- Réf. : Oracle Corp. (2023) Object-Relational Developer's Guide; Date (2004) Intro. to Database Systems; Booch et al. (2005) UML User Guide.
-- SCRIPT : INSERT — Package 2 : Centre d'Entraînement (Données réelles)
-- Projet : GlobalFoot
-- Sources : realmadrid.com, fcbarcelona.com, psg.fr, fcbayern.com
-- Dépendance : Requiert que tab_ville soit déjà peuplé
-- ============================================================================

SET SERVEROUTPUT ON;

-- Nettoyage préalable pour éviter les doublons
DELETE FROM tab_centre_entrainement;

-- 1. Ciudad Real Madrid - La Fábrica (Real Madrid)
INSERT INTO tab_centre_entrainement VALUES (
    CentreEntrainement_t(
        101, 'Ciudad Real Madrid - La Fábrica', 6000,
        (SELECT REF(v) FROM tab_ville v WHERE v.nom = 'Madrid'),
        'Avenida Alejandro de la Sota', DATE '2005-09-30', 'Real Madrid CF', 'A', 1200, 2022,
        '40.4789° N, 3.6119° W',
        1, NULL, 12, 1, 1, 1, 1, 'Santiago Solari'
    )
);

-- 2. Ciutat Esportiva Joan Gamper (FC Barcelone)
INSERT INTO tab_centre_entrainement VALUES (
    CentreEntrainement_t(
        102, 'Ciutat Esportiva Joan Gamper', 1400,
        (SELECT REF(v) FROM tab_ville v WHERE v.nom = 'Barcelone'),
        'Avinguda del Sol, Sant Joan Despí', DATE '2006-06-01', 'FC Barcelona', 'A', 1000, 2019,
        '41.3758° N, 2.0522° E',
        2, NULL, 9, 1, 1, 1, 1, 'José Ramón Alexanko'
    )
);

-- 3. Campus PSG / Camp des Loges (Paris Saint-Germain)
INSERT INTO tab_centre_entrainement VALUES (
    CentreEntrainement_t(
        103, 'Camp des Loges', 1500,
        (SELECT REF(v) FROM tab_ville v WHERE v.nom = 'Paris'),
        'Avenue du Président John Fitzgerald Kennedy, Saint-Germain-en-Laye', DATE '1970-08-01', 'Paris Saint-Germain FC', 'A', 1000, 2023,
        '48.9136° N, 2.0789° E',
        3, NULL, 7, 1, 1, 1, 1, 'Yohan Cabaye'
    )
);

-- 4. FC Bayern Campus (Bayern Munich)
INSERT INTO tab_centre_entrainement VALUES (
    CentreEntrainement_t(
        104, 'FC Bayern Campus', 2500,
        (SELECT REF(v) FROM tab_ville v WHERE v.nom = 'Munich'),
        'Ingolstädter Straße 272', DATE '2017-08-21', 'FC Bayern München AG', 'A', 1100, 2017,
        '48.2156° N, 11.5831° E',
        4, NULL, 8, 1, 1, 1, 1, 'Jochen Sauer'
    )
);

COMMIT;

-- Fin du script 10_insert_centre_entrainement.sql