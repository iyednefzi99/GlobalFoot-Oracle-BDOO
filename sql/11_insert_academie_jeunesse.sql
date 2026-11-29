-- ============================================================================
-- Réf. : Oracle Corp. (2023) Object-Relational Developer's Guide; Date (2004) Intro. to Database Systems; Booch et al. (2005) UML User Guide.
-- SCRIPT : INSERT — Package 2 : Académie Jeunesse (Données réelles)
-- Projet : GlobalFoot
-- Sources : fcbarcelona.com, fff.fr, ajax.nl
-- Dépendance : Requiert tab_ville (club_ref et directeur_ref liés ultérieurement)
-- ============================================================================

SET SERVEROUTPUT ON;

-- Nettoyage préalable pour éviter les doublons
DELETE FROM tab_academie_jeunesse;

-- 1. La Masia (FC Barcelone)
INSERT INTO tab_academie_jeunesse VALUES (
    AcademieJeunesse_t(
        201, 'La Masia - Centre de Formació Oriol Tort', 500,
        (SELECT REF(v) FROM tab_ville v WHERE v.nom = 'Barcelone'),
        'Avinguda del Sol, Sant Joan Despí', DATE '1979-10-20', 'FC Barcelona', 'A', 1000, 2011,
        '41.3747° N, 2.0531° E',
        1, NULL, 300, 'Label RFEF Élite', NULL, 200, 85.50
    )
);

-- 2. Clairefontaine (FFF - Équipe de France)
INSERT INTO tab_academie_jeunesse VALUES (
    AcademieJeunesse_t(
        202, 'Centre Technique National Fernand Sastre', 1000,
        (SELECT REF(v) FROM tab_ville v WHERE v.nom = 'Paris'),
        'Domaine de Montjoye, Clairefontaine-en-Yvelines', DATE '1988-06-11', 'Fédération Française de Football', 'A', 1200, 2018,
        '48.6131° N, 1.9114° E',
        2, NULL, 150, 'Label FFF Élite', NULL, 100, 90.00
    )
);

-- 3. De Toekomst (Ajax Amsterdam)
INSERT INTO tab_academie_jeunesse VALUES (
    AcademieJeunesse_t(
        203, 'Sportpark De Toekomst', 2250,
        (SELECT REF(v) FROM tab_ville v WHERE v.nom = 'Amsterdam'),
        'Borchlandweg 18, Ouder-Amstel', DATE '1996-08-14', 'AFC Ajax NV', 'A', 1100, 2016,
        '52.3114° N, 4.9383° E',
        3, NULL, 200, 'Label KNVB Internationale Top', NULL, 150, 80.00
    )
);

COMMIT;

-- Fin du script 11_insert_academie_jeunesse.sql