-- ============================================================================
-- Réf. : Oracle Corp. (2023) Object-Relational Developer's Guide; Date (2004) Intro. to Database Systems; Booch et al. (2005) UML User Guide.
-- SCRIPT : INSERT — Package 3 : Recruteur (Données réelles)
-- Projet : GlobalFoot
-- Sources : realmadrid.com, fcbarcelona.com, psg.fr
-- Dépendance : Requiert tab_association_nationale et tab_club
-- ============================================================================

SET SERVEROUTPUT ON;

-- Nettoyage préalable pour éviter les doublons
DELETE FROM tab_recruteur;

-- 1. Jean Dupont (Real Madrid, Europe de l'Ouest)
INSERT INTO tab_recruteur VALUES (
    Recruteur_t(
        501, 'Jean', 'Dupont', DATE '1981-05-14',
        (SELECT REF(a) FROM tab_association_nationale a WHERE a.code_fifa = 'FRA'),
        'FIFAREC001', 'LICREC001', 'Français, Espagnol, Anglais',
        '+34620000001', NULL, NULL, 95000.00,
        'FRREC001', 'Valide', 1, 'O+', 0,
        jersey_history_tab_t(),
        'Europe de l''Ouest',
        (SELECT REF(c) FROM tab_club c WHERE c.nom = 'Real Madrid'),
        DATE '2020-01-01', 50, 75.50,
        'Réseau de clubs européens, centres de formation, agents'
    )
);

-- 2. Carlos Silva (FC Barcelone, Amérique du Sud)
INSERT INTO tab_recruteur VALUES (
    Recruteur_t(
        502, 'Carlos', 'Silva', DATE '1977-11-28',
        (SELECT REF(a) FROM tab_association_nationale a WHERE a.code_fifa = 'BRA'),
        'FIFAREC002', 'LICREC002', 'Portugais, Espagnol, Anglais',
        '+34620000002', NULL, NULL, 90000.00,
        'BRREC002', 'Valide', 1, 'A+', 0,
        jersey_history_tab_t(),
        'Amérique du Sud',
        (SELECT REF(c) FROM tab_club c WHERE c.nom = 'FC Barcelone'),
        DATE '2019-06-15', 30, 70.00,
        'Réseau de clubs brésiliens, argentins, colombiens'
    )
);

-- 3. Pierre Moreau (PSG, France et Afrique de l'Ouest)
INSERT INTO tab_recruteur VALUES (
    Recruteur_t(
        503, 'Pierre', 'Moreau', DATE '1984-03-09',
        (SELECT REF(a) FROM tab_association_nationale a WHERE a.code_fifa = 'FRA'),
        'FIFAREC003', 'LICREC003', 'Français, Anglais',
        '+33620000003', NULL, NULL, 85000.00,
        'FRREC003', 'Valide', 1, 'B+', 0,
        jersey_history_tab_t(),
        'France, Afrique de l''Ouest',
        (SELECT REF(c) FROM tab_club c WHERE c.nom = 'Paris Saint-Germain'),
        DATE '2021-03-01', 25, 68.00,
        'Réseau de clubs français, sénégalais, ivoiriens'
    )
);

COMMIT;

-- Fin du script 21_insert_recruteur.sql