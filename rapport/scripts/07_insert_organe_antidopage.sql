-- ============================================================================
-- Réf. : Oracle Corp. (2023) Object-Relational Developer's Guide; Date (2004) Intro. to Database Systems; Booch et al. (2005) UML User Guide.
-- SCRIPT : INSERT — Package 1 : Organe Antidopage (Données réelles)
-- Projet : GlobalFoot
-- Sources : wada-ama.org, afld.fr, nada.de
-- ============================================================================

SET SERVEROUTPUT ON;

-- Nettoyage préalable pour éviter les doublons
-- Sources données : https://afld.fr, https://nada.de, https://wada-ama.org
DELETE FROM tab_organe_antidopage;

-- 1. Agence Française de Lutte contre le Dopage (France)
INSERT INTO tab_organe_antidopage VALUES (
    OrganeAntidopage_t(
        501, 'Agence Française de Lutte contre le Dopage (AFLD)', 'Paris, France', 2006,
        'Béatrice Bourgeois-Machureau', 'https://afld.fr', 12000000.00, 1,
        1, 'Laboratoire Antidopage Français (LADF - Orsay)', DATE '2006-09-01', 8000,
        'Stéroïdes anabolisants, EPO, HGH, Cannabis, Cocaïne, Stimulants, Narcotiques, Bêta-bloquants, Diurétiques, Masquants',
        (SELECT REF(a) FROM tab_association_nationale a WHERE a.code_fifa = 'FRA')
    )
);

-- 2. Agence Mondiale Antidopage (AMA / WADA - Siège à Montréal, Canada)
INSERT INTO tab_organe_antidopage VALUES (
    OrganeAntidopage_t(
        502, 'Agence Mondiale Antidopage (AMA)', 'Montréal, Canada', 1999,
        'Witold Bańka', 'https://wada-ama.org', 50000000.00, 1,
        2, 'Réseau mondial des laboratoires accrédités AMA', DATE '1999-11-10', 50000,
        'Code mondial antidopage - Liste des substances et méthodes interdites',
        (SELECT REF(a) FROM tab_association_nationale a WHERE a.code_fifa = 'CAN')
    )
);

-- 3. NADA Allemagne (Bonn, Allemagne)
INSERT INTO tab_organe_antidopage VALUES (
    OrganeAntidopage_t(
        503, 'Nationale Anti Doping Agentur Deutschland (NADA)', 'Bonn, Allemagne', 2002,
        'Lars Mortsiefer', 'https://nada.de', 15000000.00, 1,
        3, 'Laboratoire de Cologne / Kreischa (Accrédité AMA)', DATE '2002-07-15', 12000,
        'Stéroïdes anabolisants, EPO, HGH, Cannabis, Cocaïne, Stimulants, Hormone de croissance',
        (SELECT REF(a) FROM tab_association_nationale a WHERE a.code_fifa = 'GER')
    )
);

COMMIT;

-- Fin du script 07_insert_organe_antidopage.sql