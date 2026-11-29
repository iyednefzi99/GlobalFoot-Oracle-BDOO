-- ============================================================================
-- Réf. : Oracle Corp. (2023) Object-Relational Developer's Guide; Date (2004) Intro. to Database Systems; Booch et al. (2005) UML User Guide.
-- SCRIPT : INSERT / MERGE — Package 4 : Club (16 clubs réels 2026)
-- Projet : GlobalFoot
-- Sources : transfermarkt.com, sites officiels des clubs
-- Dépendance : tab_association_nationale, tab_stade (ligue_ref lié après Package 5)
-- ============================================================================
-- Sources données : https://acmilan.com, https://acmilan.com/logo.png, https://arsenal.com, https://arsenal.com/logo.png, https://bvb.de, https://bvb.de/logo.png, https://clubamerica.com.mx, https://clubamerica.com.mx/logo.png, https://fcbarcelona.com, https://fcbarcelona.com/logo.png, https://fcbayern.com, https://fcbayern.com/logo.png, https://flamengo.com.br, https://flamengo.com.br/logo.png, https://frontale.co.jp, https://frontale.co.jp/logo.png, https://inter.it, https://inter.it/logo.png, https://intermiamicf.com, https://intermiamicf.com/logo.png, https://juventus.com, https://juventus.com/logo.png, https://liverpoolfc.com, https://liverpoolfc.com/logo.png, https://mancity.com, https://mancity.com/logo.png, https://psg.fr, https://psg.fr/logo.png, https://realmadrid.com, https://realmadrid.com/logo.png, https://ulsanhd.com, https://ulsanhd.com/logo.png

SET SERVEROUTPUT ON;

MERGE INTO tab_club dst
USING (
    -- ========================================================================
    -- ESPAGNE
    -- ========================================================================
    SELECT Club_t(
        2, 'Real Madrid', 'RMA',
        (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'ESP'),
        1902, 'Blanc', 'Merengue', 'https://realmadrid.com', 800000000,
        'Florentino Pérez', NULL, 1, 'https://realmadrid.com/logo.png', 1,
        (SELECT REF(s) FROM tab_stade s WHERE s.nom = 'Santiago Bernabéu'),
        'La Liga', 1, 'Ciudad Real Madrid - La Fábrica',
        'Santiago Solari', 500000000, 500000, 1, 1, DATE '1902-03-06'
    ) AS obj FROM dual
    UNION ALL
    SELECT Club_t(
        3, 'FC Barcelone', 'BAR',
        (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'ESP'),
        1899, 'Bleu et grenat', 'Blaugrana', 'https://fcbarcelona.com', 600000000,
        'Joan Laporta', NULL, 2, 'https://fcbarcelona.com/logo.png', 1,
        (SELECT REF(s) FROM tab_stade s WHERE s.nom = 'Camp Nou'),
        'La Liga', 2, 'Ciutat Esportiva Joan Gamper',
        'José Ramón Alexanko', 300000000, 300000, 1, 1, DATE '1899-11-29'
    ) FROM dual
    UNION ALL
    -- ========================================================================
    -- FRANCE
    -- ========================================================================
    SELECT Club_t(
        4, 'Paris Saint-Germain', 'PSG',
        (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'FRA'),
        1970, 'Bleu et rouge', 'Parisiens', 'https://psg.fr', 700000000,
        'Nasser Al-Khelaïfi', NULL, 1, 'https://psg.fr/logo.png', 1,
        (SELECT REF(s) FROM tab_stade s WHERE s.nom = 'Parc des Princes'),
        'Ligue 1', 1, 'Campus PSG / Camp des Loges',
        'Yohan Cabaye', 400000000, 400000, 1, 1, DATE '1970-08-12'
    ) FROM dual
    UNION ALL
    -- ========================================================================
    -- ANGLETERRE
    -- ========================================================================
    SELECT Club_t(
        5, 'Manchester City', 'MCI',
        (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'ENG'),
        1880, 'Bleu ciel', 'Citizens', 'https://mancity.com', 900000000,
        'Khaldoon Al Mubarak', NULL, 1, 'https://mancity.com/logo.png', 1,
        NULL,
        'Premier League', 1, 'City Football Academy',
        'Thomas Krücken', 500000000, 600000, 1, 1, DATE '1880-04-16'
    ) FROM dual
    UNION ALL
    SELECT Club_t(
        6, 'Liverpool FC', 'LIV',
        (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'ENG'),
        1892, 'Rouge', 'The Reds', 'https://liverpoolfc.com', 800000000,
        'John W. Henry', NULL, 2, 'https://liverpoolfc.com/logo.png', 1,
        NULL,
        'Premier League', 2, 'AXA Training Centre',
        'Alex Inglethorpe', 400000000, 350000, 1, 0, DATE '1892-06-03'
    ) FROM dual
    UNION ALL
    SELECT Club_t(
        7, 'Arsenal FC', 'ARS',
        (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'ENG'),
        1886, 'Rouge et blanc', 'The Gunners', 'https://arsenal.com', 600000000,
        'Stan Kroenke', NULL, 3, 'https://arsenal.com/logo.png', 1,
        NULL,
        'Premier League', 3, 'Hale End Academy',
        'Per Mertesacker', 300000000, 300000, 1, 0, DATE '1886-12-01'
    ) FROM dual
    UNION ALL
    -- ========================================================================
    -- ALLEMAGNE
    -- ========================================================================
    SELECT Club_t(
        8, 'Bayern Munich', 'FCB',
        (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'GER'),
        1900, 'Rouge et blanc', 'Die Roten', 'https://fcbayern.com', 700000000,
        'Herbert Hainer', NULL, 1, 'https://fcbayern.com/logo.png', 1,
        (SELECT REF(s) FROM tab_stade s WHERE s.nom = 'Allianz Arena'),
        'Bundesliga', 1, 'FC Bayern Campus',
        'Jochen Sauer', 400000000, 450000, 1, 0, DATE '1900-02-27'
    ) FROM dual
    UNION ALL
    SELECT Club_t(
        9, 'Borussia Dortmund', 'BVB',
        (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'GER'),
        1909, 'Jaune et noir', 'Die Schwarzgelben', 'https://bvb.de', 400000000,
        'Hans-Joachim Watzke', NULL, 3, 'https://bvb.de/logo.png', 1,
        NULL,
        'Bundesliga', 3, 'BVB Evonik Fußballakademie',
        'Lars Ricken', 200000000, 200000, 1, 0, DATE '1909-12-10'
    ) FROM dual
    UNION ALL
    -- ========================================================================
    -- ITALIE
    -- ========================================================================
    SELECT Club_t(
        10, 'Juventus', 'JUV',
        (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'ITA'),
        1897, 'Noir et blanc', 'La Vecchia Signora', 'https://juventus.com', 300000000,
        'Gianluca Ferrero', NULL, 4, 'https://juventus.com/logo.png', 1,
        (SELECT REF(s) FROM tab_stade s WHERE s.nom = 'Juventus Stadium'),
        'Serie A', 4, 'JTC Continassa',
        'Massimiliano Scaglia', 200000000, 200000, 0, 1, DATE '1897-11-01'
    ) FROM dual
    UNION ALL
    SELECT Club_t(
        11, 'AC Milan', 'MIL',
        (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'ITA'),
        1899, 'Rouge et noir', 'Rossoneri', 'https://acmilan.com', 350000000,
        'Gerry Cardinale', NULL, 5, 'https://acmilan.com/logo.png', 1,
        NULL,
        'Serie A', 5, 'Centro Sportivo Vismara',
        'Vincenzo Vergine', 150000000, 150000, 0, 1, DATE '1899-12-16'
    ) FROM dual
    UNION ALL
    SELECT Club_t(
        12, 'Inter Milan', 'INT',
        (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'ITA'),
        1908, 'Noir et bleu', 'Nerazzurri', 'https://inter.it', 350000000,
        'Giuseppe Marotta', NULL, 2, 'https://inter.it/logo.png', 1,
        NULL,
        'Serie A', 2, 'KONAMI Youth Development Centre',
        'Massimo Tarantino', 150000000, 150000, 0, 1, DATE '1908-03-09'
    ) FROM dual
    UNION ALL
    -- ========================================================================
    -- BRÉSIL
    -- ========================================================================
    SELECT Club_t(
        13, 'Flamengo', 'FLA',
        (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'BRA'),
        1895, 'Rouge et noir', 'Mengão', 'https://flamengo.com.br', 200000000,
        'Luiz Eduardo Baptista', NULL, 1, 'https://flamengo.com.br/logo.png', 1,
        NULL,
        'Campeonato Brasileiro Série A', 1, 'Ninho do Urubu',
        'Carlos Noval', 100000000, 100000, 1, 0, DATE '1895-11-17'
    ) FROM dual
    UNION ALL
    -- ========================================================================
    -- MEXIQUE
    -- ========================================================================
    SELECT Club_t(
        14, 'Club América', 'AME',
        (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'MEX'),
        1916, 'Jaune et bleu', 'Las Águilas', 'https://clubamerica.com.mx', 150000000,
        'Santiago Baños', NULL, 1, 'https://clubamerica.com.mx/logo.png', 1,
        NULL,
        'Liga MX', 1, 'Instalaciones Club América Coapa',
        'Raúl Herrera', 80000000, 80000, 1, 0, DATE '1916-10-12'
    ) FROM dual
    UNION ALL
    -- ========================================================================
    -- ÉTATS-UNIS
    -- ========================================================================
    SELECT Club_t(
        15, 'Inter Miami CF', 'MIA',
        (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'USA'),
        2018, 'Rose et noir', 'The Herons', 'https://intermiamicf.com', 100000000,
        'Jorge Mas', NULL, 1, 'https://intermiamicf.com/logo.png', 1,
        NULL,
        'Major League Soccer', 1, 'Florida Blue Training Center',
        'Víctor Oliver', 50000000, 50000, 1, 0, DATE '2018-01-29'
    ) FROM dual
    UNION ALL
    -- ========================================================================
    -- JAPON
    -- ========================================================================
    SELECT Club_t(
        16, 'Kawasaki Frontale', 'KAW',
        (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'JPN'),
        1955, 'Bleu ciel et noir', 'Frontale', 'https://frontale.co.jp', 50000000,
        'Akihiro Yoshida', NULL, 1, 'https://frontale.co.jp/logo.png', 1,
        NULL,
        'J1 League', 1, 'Asao Ground',
        'Takashi Naito', 30000000, 30000, 1, 0, DATE '1955-01-01'
    ) FROM dual
    UNION ALL
    -- ========================================================================
    -- CORÉE DU SUD
    -- ========================================================================
    SELECT Club_t(
        17, 'Ulsan HD FC', 'ULS',
        (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'KOR'),
        1983, 'Bleu et jaune', 'Tigers', 'https://ulsanhd.com', 40000000,
        'Kim Kwang-kook', NULL, 1, 'https://ulsanhd.com/logo.png', 1,
        NULL,
        'K League 1', 1, 'Ulsan Clubhouse',
        'Park Joo-ho', 20000000, 20000, 1, 0, DATE '1983-01-01'
    ) FROM dual
) src
ON (dst.equipe_id = src.obj.equipe_id)
WHEN MATCHED THEN
    UPDATE SET
        dst.nom                      = src.obj.nom,
        dst.nom_court                = src.obj.nom_court,
        dst.pays_ref                 = src.obj.pays_ref,
        dst.annee_fondation          = src.obj.annee_fondation,
        dst.couleurs                 = src.obj.couleurs,
        dst.surnom                   = src.obj.surnom,
        dst.site_web                 = src.obj.site_web,
        dst.budget                   = src.obj.budget,
        dst.presidente               = src.obj.presidente,
        dst.classement               = src.obj.classement,
        dst.logo_url                 = src.obj.logo_url,
        dst.est_professionnel        = src.obj.est_professionnel,
        dst.stade_domicile_ref       = src.obj.stade_domicile_ref,
        dst.division_actuelle        = src.obj.division_actuelle,
        dst.classement_club          = src.obj.classement_club,
        dst.centre_formation         = src.obj.centre_formation,
        dst.directeur_academie       = src.obj.directeur_academie,
        dst.valeur_droits_tv         = src.obj.valeur_droits_tv,
        dst.nb_supporters            = src.obj.nb_supporters,
        dst.a_equipe_feminine        = src.obj.a_equipe_feminine,
        dst.a_equipe_reserve         = src.obj.a_equipe_reserve,
        dst.date_creation_officielle = src.obj.date_creation_officielle
WHEN NOT MATCHED THEN
    INSERT VALUES (src.obj);

COMMIT;

-- Fin du script 23_insert_club.sql
