-- ============================================================================
-- Réf. : Oracle Corp. (2023) Object-Relational Developer's Guide; Date (2004) Intro. to Database Systems; Booch et al. (2005) UML User Guide.
-- SCRIPT : INSERT — Package 1 : Association Nationale (24 pays réels)
-- Projet : GlobalFoot
-- Sources : fifa.com (Member Associations & World Ranking 2026)
-- ============================================================================

SET SERVEROUTPUT ON;

-- UEFA (Europe)
-- Sources données : https://afa.com.ar, https://auf.org.uy, https://canadasoccer.com, https://cbf.com.br, https://dfb.de, https://fcf.com.co, https://fecafoot-officiel.com, https://fff.fr, https://ffiri.ir, https://figc.it, https://fmf.mx, https://footballaustralia.com.au, https://fpf.pt, https://frmf.ma, https://fsfoot.sn, https://jfa.jp, https://kfa.or.kr, https://knvb.nl, https://nzfootball.co.nz, https://rbfa.be, https://rfef.es, https://thefa.com, https://thenff.com, https://ussoccer.com
INSERT INTO tab_association_nationale VALUES (
    AssociationNationale_t(
        101, 'Fédération Française de Football', 'Paris, France', 1919,
        'Philippe Diallo', 'https://fff.fr', 250000000.00, 1,
        1, 'FRA', 'France', (SELECT REF(c) FROM tab_confederation c WHERE c.code_abbr = 'UEFA'),
        'Philippe Diallo', 1919, 14000, 'Stade de France', 2, 250000000.00
    )
);

INSERT INTO tab_association_nationale VALUES (
    AssociationNationale_t(
        102, 'Real Federación Española de Fútbol', 'Las Rozas, Espagne', 1909,
        'Rafael Louzán', 'https://rfef.es', 380000000.00, 1,
        2, 'ESP', 'Espagne', (SELECT REF(c) FROM tab_confederation c WHERE c.code_abbr = 'UEFA'),
        'Rafael Louzán', 1913, 21000, 'Santiago Bernabéu', 3, 380000000.00
    )
);

INSERT INTO tab_association_nationale VALUES (
    AssociationNationale_t(
        103, 'Deutscher Fußball-Bund', 'Francfort, Allemagne', 1900,
        'Bernd Neuendorf', 'https://dfb.de', 400000000.00, 1,
        3, 'GER', 'Allemagne', (SELECT REF(c) FROM tab_confederation c WHERE c.code_abbr = 'UEFA'),
        'Bernd Neuendorf', 1904, 24000, 'Allianz Arena', 11, 400000000.00
    )
);

INSERT INTO tab_association_nationale VALUES (
    AssociationNationale_t(
        104, 'Federazione Italiana Giuoco Calcio', 'Rome, Italie', 1898,
        'Gabriele Gravina', 'https://figc.it', 210000000.00, 1,
        4, 'ITA', 'Italie', (SELECT REF(c) FROM tab_confederation c WHERE c.code_abbr = 'UEFA'),
        'Gabriele Gravina', 1905, 12000, 'Stade Olympique de Rome', 9, 210000000.00
    )
);

INSERT INTO tab_association_nationale VALUES (
    AssociationNationale_t(
        105, 'The Football Association', 'Londres, Angleterre', 1863,
        'Debbie Hewitt', 'https://thefa.com', 500000000.00, 1,
        5, 'ENG', 'Angleterre', (SELECT REF(c) FROM tab_confederation c WHERE c.code_abbr = 'UEFA'),
        'Debbie Hewitt', 1905, 40000, 'Stade de Wembley', 4, 500000000.00
    )
);

INSERT INTO tab_association_nationale VALUES (
    AssociationNationale_t(
        106, 'Koninklijke Nederlandse Voetbalbond', 'Zeist, Pays-Bas', 1889,
        'Frank Paauw', 'https://knvb.nl', 130000000.00, 1,
        6, 'NED', 'Pays-Bas', (SELECT REF(c) FROM tab_confederation c WHERE c.code_abbr = 'UEFA'),
        'Frank Paauw', 1904, 3000, 'Johan Cruyff Arena', 7, 130000000.00
    )
);

INSERT INTO tab_association_nationale VALUES (
    AssociationNationale_t(
        107, 'Federação Portuguesa de Futebol', 'Oeiras, Portugal', 1914,
        'Fernando Gomes', 'https://fpf.pt', 120000000.00, 1,
        7, 'POR', 'Portugal', (SELECT REF(c) FROM tab_confederation c WHERE c.code_abbr = 'UEFA'),
        'Fernando Gomes', 1923, 1800, 'Estádio da Luz', 6, 120000000.00
    )
);

INSERT INTO tab_association_nationale VALUES (
    AssociationNationale_t(
        108, 'Royal Belgian Football Association', 'Tubize, Belgique', 1895,
        'Pascale Van Damme', 'https://rbfa.be', 95000000.00, 1,
        8, 'BEL', 'Belgique', (SELECT REF(c) FROM tab_confederation c WHERE c.code_abbr = 'UEFA'),
        'Pascale Van Damme', 1904, 1900, 'Stade Roi Baudouin', 8, 95000000.00
    )
);

-- CONMEBOL (Amérique du Sud)
INSERT INTO tab_association_nationale VALUES (
    AssociationNationale_t(
        109, 'Confederação Brasileira de Futebol', 'Rio de Janeiro, Brésil', 1914,
        'Ednaldo Rodrigues', 'https://cbf.com.br', 220000000.00, 1,
        9, 'BRA', 'Brésil', (SELECT REF(c) FROM tab_confederation c WHERE c.code_abbr = 'CONMEBOL'),
        'Ednaldo Rodrigues', 1923, 800, 'Maracanã', 5, 220000000.00
    )
);

INSERT INTO tab_association_nationale VALUES (
    AssociationNationale_t(
        110, 'Asociación del Fútbol Argentino', 'Buenos Aires, Argentine', 1893,
        'Claudio Tapia', 'https://afa.com.ar', 180000000.00, 1,
        10, 'ARG', 'Argentine', (SELECT REF(c) FROM tab_confederation c WHERE c.code_abbr = 'CONMEBOL'),
        'Claudio Tapia', 1912, 3500, 'Stade Monumental', 1, 180000000.00
    )
);

INSERT INTO tab_association_nationale VALUES (
    AssociationNationale_t(
        111, 'Asociación Uruguaya de Fútbol', 'Montevideo, Uruguay', 1900,
        'Ignacio Alonso', 'https://auf.org.uy', 45000000.00, 1,
        11, 'URU', 'Uruguay', (SELECT REF(c) FROM tab_confederation c WHERE c.code_abbr = 'CONMEBOL'),
        'Ignacio Alonso', 1923, 600, 'Stade Centenario', 14, 45000000.00
    )
);

INSERT INTO tab_association_nationale VALUES (
    AssociationNationale_t(
        112, 'Federación Colombiana de Fútbol', 'Bogotá, Colombie', 1924,
        'Ramón Jesurún', 'https://fcf.com.co', 60000000.00, 1,
        12, 'COL', 'Colombie', (SELECT REF(c) FROM tab_confederation c WHERE c.code_abbr = 'CONMEBOL'),
        'Ramón Jesurún', 1936, 500, 'Stade Metropolitano Roberto Meléndez', 12, 60000000.00
    )
);

-- CAF (Afrique)
INSERT INTO tab_association_nationale VALUES (
    AssociationNationale_t(
        113, 'Fédération Sénégalaise de Football', 'Dakar, Sénégal', 1960,
        'Augustin Senghor', 'https://fsfoot.sn', 18000000.00, 1,
        13, 'SEN', 'Sénégal', (SELECT REF(c) FROM tab_confederation c WHERE c.code_abbr = 'CAF'),
        'Augustin Senghor', 1964, 300, 'Stade Abdoulaye Wade', 17, 18000000.00
    )
);

INSERT INTO tab_association_nationale VALUES (
    AssociationNationale_t(
        114, 'Fédération Camerounaise de Football', 'Yaoundé, Cameroun', 1959,
        'Samuel Eto''o', 'https://fecafoot-officiel.com', 20000000.00, 1,
        14, 'CMR', 'Cameroun', (SELECT REF(c) FROM tab_confederation c WHERE c.code_abbr = 'CAF'),
        'Samuel Eto''o', 1962, 350, 'Stade d''Olembé', 49, 20000000.00
    )
);

INSERT INTO tab_association_nationale VALUES (
    AssociationNationale_t(
        115, 'Fédération Royale Marocaine de Football', 'Salé, Maroc', 1955,
        'Fouzi Lekjaa', 'https://frmf.ma', 90000000.00, 1,
        15, 'MAR', 'Maroc', (SELECT REF(c) FROM tab_confederation c WHERE c.code_abbr = 'CAF'),
        'Fouzi Lekjaa', 1960, 1200, 'Stade Prince Moulay Abdellah', 13, 90000000.00
    )
);

INSERT INTO tab_association_nationale VALUES (
    AssociationNationale_t(
        116, 'Nigeria Football Federation', 'Abuja, Nigeria', 1945,
        'Ibrahim Gusau', 'https://thenff.com', 35000000.00, 1,
        16, 'NGA', 'Nigeria', (SELECT REF(c) FROM tab_confederation c WHERE c.code_abbr = 'CAF'),
        'Ibrahim Gusau', 1960, 450, 'Stade Moshood Abiola', 36, 35000000.00
    )
);

-- AFC (Asie)
INSERT INTO tab_association_nationale VALUES (
    AssociationNationale_t(
        117, 'Japan Football Association', 'Tokyo, Japon', 1921,
        'Tsuneyasu Miyamoto', 'https://jfa.jp', 160000000.00, 1,
        17, 'JPN', 'Japon', (SELECT REF(c) FROM tab_confederation c WHERE c.code_abbr = 'AFC'),
        'Tsuneyasu Miyamoto', 1929, 28000, 'Stade de Saitama', 15, 160000000.00
    )
);

INSERT INTO tab_association_nationale VALUES (
    AssociationNationale_t(
        118, 'Korea Football Association', 'Séoul, Corée du Sud', 1933,
        'Chung Mong-gyu', 'https://kfa.or.kr', 110000000.00, 1,
        18, 'KOR', 'Corée du Sud', (SELECT REF(c) FROM tab_confederation c WHERE c.code_abbr = 'AFC'),
        'Chung Mong-gyu', 1948, 2500, 'Stade de la Coupe du Monde de Séoul', 23, 110000000.00
    )
);

INSERT INTO tab_association_nationale VALUES (
    AssociationNationale_t(
        119, 'Football Federation Islamic Republic of Iran', 'Téhéran, Iran', 1920,
        'Mehdi Taj', 'https://ffiri.ir', 30000000.00, 1,
        19, 'IRN', 'Iran', (SELECT REF(c) FROM tab_confederation c WHERE c.code_abbr = 'AFC'),
        'Mehdi Taj', 1948, 900, 'Stade Azadi', 19, 30000000.00
    )
);

-- CONCACAF (Amérique du Nord)
INSERT INTO tab_association_nationale VALUES (
    AssociationNationale_t(
        120, 'United States Soccer Federation', 'Chicago, États-Unis', 1913,
        'Cindy Parlow Cone', 'https://ussoccer.com', 190000000.00, 1,
        20, 'USA', 'États-Unis', (SELECT REF(c) FROM tab_confederation c WHERE c.code_abbr = 'CONCACAF'),
        'Cindy Parlow Cone', 1914, 9000, 'Stade Hard Rock', 18, 190000000.00
    )
);

INSERT INTO tab_association_nationale VALUES (
    AssociationNationale_t(
        121, 'Federación Mexicana de Fútbol', 'Toluca, Mexique', 1927,
        'Ivar Sisniega', 'https://fmf.mx', 140000000.00, 1,
        21, 'MEX', 'Mexique', (SELECT REF(c) FROM tab_confederation c WHERE c.code_abbr = 'CONCACAF'),
        'Ivar Sisniega', 1929, 1500, 'Stade Azteca', 16, 140000000.00
    )
);

INSERT INTO tab_association_nationale VALUES (
    AssociationNationale_t(
        122, 'Canadian Soccer Association', 'Ottawa, Canada', 1912,
        'Peter Augruso', 'https://canadasoccer.com', 55000000.00, 1,
        22, 'CAN', 'Canada', (SELECT REF(c) FROM tab_confederation c WHERE c.code_abbr = 'CONCACAF'),
        'Peter Augruso', 1913, 1200, 'Stade BMO', 35, 55000000.00
    )
);

-- OFC & AFC (Océanie)
INSERT INTO tab_association_nationale VALUES (
    AssociationNationale_t(
        123, 'New Zealand Football', 'Auckland, Nouvelle-Zélande', 1891,
        'Andrew Pragnell', 'https://nzfootball.co.nz', 15000000.00, 1,
        23, 'NZL', 'Nouvelle-Zélande', (SELECT REF(c) FROM tab_confederation c WHERE c.code_abbr = 'OFC'),
        'Andrew Pragnell', 1948, 400, 'Stade North Harbour', 89, 15000000.00
    )
);

INSERT INTO tab_association_nationale VALUES (
    AssociationNationale_t(
        124, 'Football Australia', 'Sydney, Australie', 1911,
        'James Johnson', 'https://footballaustralia.com.au', 95000000.00, 1,
        24, 'AUS', 'Australie', (SELECT REF(c) FROM tab_confederation c WHERE c.code_abbr = 'AFC'),
        'James Johnson', 1956, 2300, 'Melbourne Cricket Ground', 24, 95000000.00
    )
);

COMMIT;

-- Fin du script 02_insert_association_nationale.sql