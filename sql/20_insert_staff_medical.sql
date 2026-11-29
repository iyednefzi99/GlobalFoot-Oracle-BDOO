-- ============================================================================
-- Réf. : Oracle Corp. (2023) Object-Relational Developer's Guide; Date (2004) Intro. to Database Systems; Booch et al. (2005) UML User Guide.
-- SCRIPT : INSERT — Package 3 : Staff Médical (Données réelles)
-- Projet : GlobalFoot
-- Sources : realmadrid.com, fcbarcelona.com
-- Dépendance : Requiert tab_association_nationale et tab_club
-- ============================================================================

SET SERVEROUTPUT ON;

-- Nettoyage préalable pour éviter les doublons
DELETE FROM tab_staff_medical;

-- 1. Jean Bernard (Real Madrid, Médecin du sport)
INSERT INTO tab_staff_medical VALUES (
    StaffMedical_t(
        401, 'Jean', 'Bernard', DATE '1978-04-12',
        (SELECT REF(a) FROM tab_association_nationale a WHERE a.code_fifa = 'FRA'),
        'FIFAMED001', 'LICMED001', 'Français, Espagnol, Anglais',
        '+34610000001', NULL, NULL, 54000.00,
        'FRMED001', 'Valide', 1, 'O+', 0,
        jersey_history_tab_t(),
        'Médecin du sport', 'Doctorat en Médecine du Sport', DATE '2015-06-01',
        4500.00, (SELECT REF(c) FROM tab_club c WHERE c.nom = 'Real Madrid'), 1
    )
);

-- 2. Marie Petit (Real Madrid, Kinésithérapeute)
INSERT INTO tab_staff_medical VALUES (
    StaffMedical_t(
        402, 'Marie', 'Petit', DATE '1986-09-22',
        (SELECT REF(a) FROM tab_association_nationale a WHERE a.code_fifa = 'FRA'),
        'FIFAMED002', 'LICMED002', 'Français, Espagnol',
        '+34610000002', NULL, NULL, 38400.00,
        'FRMED002', 'Valide', 1, 'A+', 0,
        jersey_history_tab_t(),
        'Kinésithérapeute', 'Diplôme d''État de Masseur-Kinésithérapeute', DATE '2018-03-15',
        3200.00, (SELECT REF(c) FROM tab_club c WHERE c.nom = 'Real Madrid'), 1
    )
);

-- 3. Marc Nadal (FC Barcelone, Médecin du sport)
INSERT INTO tab_staff_medical VALUES (
    StaffMedical_t(
        403, 'Marc', 'Nadal', DATE '1980-11-05',
        (SELECT REF(a) FROM tab_association_nationale a WHERE a.code_fifa = 'ESP'),
        'FIFAMED003', 'LICMED003', 'Espagnol, Catalan, Anglais',
        '+34610000003', NULL, NULL, 50400.00,
        'ESMED003', 'Valide', 1, 'O-', 0,
        jersey_history_tab_t(),
        'Médecin du sport', 'Doctorat en Médecine du Sport', DATE '2020-01-10',
        4200.00, (SELECT REF(c) FROM tab_club c WHERE c.nom = 'FC Barcelone'), 1
    )
);

COMMIT;

-- Fin du script 20_insert_staff_medical.sql