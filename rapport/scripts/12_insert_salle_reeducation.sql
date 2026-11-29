-- ============================================================================
-- Réf. : Oracle Corp. (2023) Object-Relational Developer's Guide; Date (2004) Intro. to Database Systems; Booch et al. (2005) UML User Guide.
-- SCRIPT : INSERT — Package 2 : Salle de Rééducation (Données réelles)
-- Projet : GlobalFoot
-- Dépendance : Requiert tab_ville (club_ref et medecin_responsable_ref liés ultérieurement)
-- ============================================================================

SET SERVEROUTPUT ON;

-- Nettoyage préalable pour éviter les doublons
DELETE FROM tab_salle_reeducation;

-- 1. Centre de Rééducation Real Madrid (Madrid)
INSERT INTO tab_salle_reeducation VALUES (
    SalleReeducation_t(
        301, 'Centre de Rééducation Real Madrid', 50,
        (SELECT REF(v) FROM tab_ville v WHERE v.nom = 'Madrid'),
        'Ciudad Real Madrid, Valdebebas', DATE '2005-09-30', 'Real Madrid CF', 'A', 800, 2022,
        '40.4792° N, 3.6125° W',
        1, NULL, 'Cryothérapie, Ultrason, Électrostimulation, Tapis de course, Piscine',
        20, NULL, 'Kinésithérapie, Ostéopathie, Rééducation fonctionnelle', 1
    )
);

-- 2. Centre de Rééducation FC Barcelone (Barcelone)
INSERT INTO tab_salle_reeducation VALUES (
    SalleReeducation_t(
        302, 'Centre de Rééducation FC Barcelone', 40,
        (SELECT REF(v) FROM tab_ville v WHERE v.nom = 'Barcelone'),
        'Ciutat Esportiva Joan Gamper, Sant Joan Despí', DATE '2006-06-01', 'FC Barcelona', 'A', 800, 2019,
        '41.3755° N, 2.0528° E',
        2, NULL, 'Cryothérapie, Piscine, Ultrason, Vélo, Tapis de marche',
        15, NULL, 'Kinésithérapie, Ostéopathie, Rééducation fonctionnelle', 1
    )
);

COMMIT;

-- Fin du script 12_insert_salle_reeducation.sql