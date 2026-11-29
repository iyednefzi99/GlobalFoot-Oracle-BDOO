-- ============================================================================
-- Réf. : Oracle Corp. (2023) Object-Relational Developer's Guide; Date (2004) Intro. to Database Systems; Booch et al. (2005) UML User Guide.
-- SCRIPT : INSERT — Package 3 : Joueur (18 joueurs réels 2026)
-- Projet : GlobalFoot
-- Sources : transfermarkt.com, whoscored.com, fbref.com
-- Dépendance : tab_association_nationale (club_employeur_ref, selection_nationale_ref, postes liés ultérieurement)
-- ============================================================================

SET SERVEROUTPUT ON;

-- Nettoyage préalable pour éviter les doublons
DELETE FROM tab_joueur;

-- 1. Kylian Mbappé (Real Madrid, France)
INSERT INTO tab_joueur VALUES (
    Joueur_t(
        1, 'Kylian', 'Mbappé', DATE '1998-12-20',
        (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'FRA'),
        'FIFA123456', 'LIC789012', 'Français, Anglais', '+33612345678',
        'Agent A', '+33698765432', 12000000, 'AB123456', 'Valide', 1, 'O+', 0,
        jersey_history_tab_t(
            jersey_info_t('2024-2025', 7, 'Paris Saint-Germain'),
            jersey_info_t('2025-2026', 7, 'Real Madrid')
        ),
        7, 7, 175.0, 73.0, 'DROIT',
        NULL, NULL, DATE '2027-06-30', 200000000, 300000000,
        NULL, NULL, NULL, DATE '2026-01-15',
        300, 100, 10, 2, 50, 30, 1, DATE '2026-03-01', 'Négatif'
    )
);

-- 2. Vinícius Júnior (Real Madrid, Brésil)
INSERT INTO tab_joueur VALUES (
    Joueur_t(
        2, 'Vinícius', 'Vinícius Júnior', DATE '2000-07-12',
        (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'BRA'),
        'FIFA789012', 'LIC345678', 'Portugais, Espagnol', '+34612345678',
        'Agent B', '+34698765432', 8000000, 'CD789012', 'Valide', 0, 'A-', 0,
        jersey_history_tab_t(
            jersey_info_t('2024-2025', 20, 'Real Madrid'),
            jersey_info_t('2025-2026', 20, 'Real Madrid')
        ),
        20, 20, 176.0, 73.0, 'GAUCHE',
        NULL, NULL, DATE '2027-06-30', 150000000, 200000000,
        NULL, NULL, NULL, DATE '2026-02-10',
        280, 80, 5, 1, 40, 20, 1, DATE '2026-02-20', 'Négatif'
    )
);

-- 3. Jude Bellingham (Real Madrid, Angleterre)
INSERT INTO tab_joueur VALUES (
    Joueur_t(
        3, 'Jude', 'Bellingham', DATE '2003-06-29',
        (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'ENG'),
        'FIFA456789', 'LIC456789', 'Anglais', '+44712345678',
        'Agent D', '+44798765432', 15000000, 'EF456789', 'Valide', 0, 'O-', 0,
        jersey_history_tab_t(
            jersey_info_t('2024-2025', 5, 'Real Madrid'),
            jersey_info_t('2025-2026', 5, 'Real Madrid')
        ),
        5, 5, 186.0, 82.0, 'DROIT',
        NULL, NULL, DATE '2029-06-30', 180000000, 250000000,
        NULL, NULL, NULL, DATE '2026-02-28',
        150, 60, 8, 0, 30, 15, 0, DATE '2026-02-20', 'Négatif'
    )
);

-- 4. Erling Haaland (Manchester City, Norvège)
INSERT INTO tab_joueur VALUES (
    Joueur_t(
        4, 'Erling', 'Haaland', DATE '2000-07-21',
        (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'NOR'),
        'FIFA567890', 'LIC567890', 'Norvégien, Anglais', '+47912345678',
        'Agent E', '+47998765432', 20000000, 'GH567890', 'Valide', 0, 'O+', 0,
        jersey_history_tab_t(
            jersey_info_t('2024-2025', 9, 'Manchester City'),
            jersey_info_t('2025-2026', 9, 'Manchester City')
        ),
        9, 9, 194.0, 88.0, 'GAUCHE',
        NULL, NULL, DATE '2027-06-30', 200000000, 220000000,
        NULL, NULL, NULL, DATE '2026-01-10',
        180, 70, 5, 1, 25, 10, 0, DATE '2026-03-05', 'Négatif'
    )
);

-- 5. Kevin De Bruyne (Manchester City, Belgique)
INSERT INTO tab_joueur VALUES (
    Joueur_t(
        5, 'Kevin', 'De Bruyne', DATE '1991-06-28',
        (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'BEL'),
        'FIFA678901', 'LIC678901', 'Néerlandais, Anglais, Français', '+44723456789',
        'Agent F', '+44798765433', 18000000, 'IJ678901', 'Valide', 0, 'A+', 0,
        jersey_history_tab_t(
            jersey_info_t('2024-2025', 7, 'Manchester City'),
            jersey_info_t('2025-2026', 7, 'Manchester City')
        ),
        7, 7, 181.0, 80.0, 'DROIT',
        NULL, NULL, DATE '2026-06-30', 80000000, 100000000,
        NULL, NULL, NULL, DATE '2026-01-15',
        150, 120, 8, 1, 60, 40, 0, DATE '2026-02-20', 'Négatif'
    )
);

-- 6. Mohamed Salah (Liverpool, Égypte)
INSERT INTO tab_joueur VALUES (
    Joueur_t(
        6, 'Mohamed', 'Salah', DATE '1992-06-15',
        (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'EGY'),
        'FIFA789012', 'LIC789012', 'Arabe, Anglais', '+20712345678',
        'Agent G', '+20798765432', 12000000, 'KL789012', 'Valide', 1, 'O+', 0,
        jersey_history_tab_t(
            jersey_info_t('2024-2025', 11, 'Liverpool'),
            jersey_info_t('2025-2026', 11, 'Liverpool')
        ),
        11, 11, 175.0, 71.0, 'DROIT',
        NULL, NULL, DATE '2025-06-30', 50000000, 70000000,
        NULL, NULL, NULL, DATE '2026-01-20',
        200, 150, 12, 2, 40, 30, 1, DATE '2026-03-01', 'Négatif'
    )
);

-- 7. Robert Lewandowski (FC Barcelone, Pologne)
INSERT INTO tab_joueur VALUES (
    Joueur_t(
        7, 'Robert', 'Lewandowski', DATE '1988-08-21',
        (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'POL'),
        'FIFA890123', 'LIC890123', 'Polonais, Espagnol, Anglais', '+48712345678',
        'Agent H', '+48798765432', 10000000, 'MN890123', 'Valide', 1, 'O-', 0,
        jersey_history_tab_t(
            jersey_info_t('2024-2025', 9, 'FC Barcelone'),
            jersey_info_t('2025-2026', 9, 'FC Barcelone')
        ),
        9, 9, 185.0, 81.0, 'DROIT',
        NULL, NULL, DATE '2026-06-30', 30000000, 40000000,
        NULL, NULL, NULL, DATE '2026-02-10',
        250, 100, 15, 3, 50, 25, 0, DATE '2026-02-20', 'Négatif'
    )
);

-- 8. Sadio Mané (Sélection du Sénégal)
INSERT INTO tab_joueur VALUES (
    Joueur_t(
        8, 'Sadio', 'Mané', DATE '1992-04-10',
        (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'SEN'),
        'FIFA901234', 'LIC901234', 'Français, Anglais', '+221612345678',
        'Agent C', '+221698765432', 6000000, 'SE345678', 'Valide', 1, 'O+', 0,
        jersey_history_tab_t(
            jersey_info_t('2024-2025', 10, 'Al-Nassr'),
            jersey_info_t('2025-2026', 10, 'Al-Nassr')
        ),
        10, 10, 174.0, 69.0, 'DROIT',
        NULL, NULL, DATE '2026-06-30', 50000000, 80000000,
        NULL, NULL, NULL, DATE '2026-01-20',
        200, 130, 15, 3, 100, 50, 1, DATE '2026-03-15', 'Négatif'
    )
);

-- 9. Marcus Rashford (Manchester United, Angleterre)
INSERT INTO tab_joueur VALUES (
    Joueur_t(
        9, 'Marcus', 'Rashford', DATE '1997-10-31',
        (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'ENG'),
        'FIFA012345', 'LIC012345', 'Anglais', '+44734567890',
        'Agent I', '+44798765434', 10000000, 'OP012345', 'Valide', 0, 'A-', 0,
        jersey_history_tab_t(
            jersey_info_t('2024-2025', 10, 'Manchester United'),
            jersey_info_t('2025-2026', 10, 'Manchester United')
        ),
        10, 10, 180.0, 77.0, 'DROIT',
        NULL, NULL, DATE '2028-06-30', 60000000, 80000000,
        NULL, NULL, NULL, DATE '2026-02-28',
        160, 70, 10, 2, 40, 20, 0, DATE '2026-02-20', 'Négatif'
    )
);

-- 10. Luis Díaz (Liverpool, Colombie)
INSERT INTO tab_joueur VALUES (
    Joueur_t(
        10, 'Luis', 'Díaz', DATE '1997-01-13',
        (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'COL'),
        'FIFA123456', 'LIC123456', 'Espagnol, Anglais', '+57712345678',
        'Agent J', '+57798765432', 8000000, 'QR123456', 'Valide', 0, 'O+', 0,
        jersey_history_tab_t(
            jersey_info_t('2024-2025', 23, 'Liverpool'),
            jersey_info_t('2025-2026', 23, 'Liverpool')
        ),
        23, 23, 178.0, 74.0, 'GAUCHE',
        NULL, NULL, DATE '2027-06-30', 70000000, 90000000,
        NULL, NULL, NULL, DATE '2026-01-15',
        140, 50, 8, 1, 30, 15, 0, DATE '2026-02-20', 'Négatif'
    )
);

-- 11. Takefusa Kubo (Real Sociedad, Japon)
INSERT INTO tab_joueur VALUES (
    Joueur_t(
        11, 'Takefusa', 'Kubo', DATE '2001-06-04',
        (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'JPN'),
        'FIFA234567', 'LIC234567', 'Japonais, Anglais, Espagnol', '+81712345678',
        'Agent K', '+81798765432', 5000000, 'ST234567', 'Valide', 0, 'B+', 0,
        jersey_history_tab_t(
            jersey_info_t('2024-2025', 20, 'Real Sociedad'),
            jersey_info_t('2025-2026', 20, 'Real Sociedad')
        ),
        20, 20, 174.0, 69.0, 'DROIT',
        NULL, NULL, DATE '2028-06-30', 40000000, 50000000,
        NULL, NULL, NULL, DATE '2026-02-28',
        120, 40, 6, 0, 30, 15, 0, DATE '2026-02-20', 'Négatif'
    )
);

-- 12. Son Heung-min (Tottenham, Corée du Sud)
INSERT INTO tab_joueur VALUES (
    Joueur_t(
        12, 'Heung-min', 'Son', DATE '1992-07-08',
        (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'KOR'),
        'FIFA345678', 'LIC345678', 'Coréen, Anglais', '+82712345678',
        'Agent L', '+82798765432', 9000000, 'UV345678', 'Valide', 1, 'A+', 0,
        jersey_history_tab_t(
            jersey_info_t('2024-2025', 7, 'Tottenham Hotspur'),
            jersey_info_t('2025-2026', 7, 'Tottenham Hotspur')
        ),
        7, 7, 183.0, 78.0, 'DROIT',
        NULL, NULL, DATE '2025-06-30', 30000000, 40000000,
        NULL, NULL, NULL, DATE '2026-01-20',
        220, 90, 12, 2, 40, 25, 0, DATE '2026-03-15', 'Négatif'
    )
);

-- 13. Alisson Becker (Liverpool, Brésil)
INSERT INTO tab_joueur VALUES (
    Joueur_t(
        13, 'Alisson', 'Becker', DATE '1992-10-02',
        (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'BRA'),
        'FIFA456789', 'LIC456789', 'Portugais, Anglais', '+55712345678',
        'Agent M', '+55798765432', 9000000, 'WX456789', 'Valide', 1, 'O+', 0,
        jersey_history_tab_t(
            jersey_info_t('2024-2025', 1, 'Liverpool'),
            jersey_info_t('2025-2026', 1, 'Liverpool')
        ),
        1, 1, 191.0, 90.0, 'DROIT',
        NULL, NULL, DATE '2027-06-30', 40000000, 50000000,
        NULL, NULL, NULL, DATE '2026-02-10',
        50, 0, 0, 0, 10, 5, 0, DATE '2026-02-20', 'Négatif'
    )
);

-- 14. Karim Benzema (Al-Ittihad, France)
INSERT INTO tab_joueur VALUES (
    Joueur_t(
        14, 'Karim', 'Benzema', DATE '1987-12-19',
        (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'FRA'),
        'FIFA567890', 'LIC567890', 'Français, Arabe', '+33712345678',
        'Agent N', '+33798765432', 8000000, 'YZ567890', 'Valide', 0, 'O+', 0,
        jersey_history_tab_t(
            jersey_info_t('2024-2025', 9, 'Al-Ittihad'),
            jersey_info_t('2025-2026', 9, 'Al-Ittihad')
        ),
        9, 9, 187.0, 81.0, 'DROIT',
        NULL, NULL, DATE '2026-06-30', 20000000, 30000000,
        NULL, NULL, NULL, DATE '2026-02-28',
        350, 200, 25, 5, 60, 40, 0, DATE '2026-02-20', 'Négatif'
    )
);

-- 15. Achraf Hakimi (PSG, Maroc)
INSERT INTO tab_joueur VALUES (
    Joueur_t(
        15, 'Achraf', 'Hakimi', DATE '1998-11-04',
        (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'MAR'),
        'FIFA678901', 'LIC678901', 'Arabe, Espagnol, Français', '+212712345678',
        'Agent O', '+212798765432', 7000000, 'AB678901', 'Valide', 0, 'O-', 0,
        jersey_history_tab_t(
            jersey_info_t('2024-2025', 2, 'Paris Saint-Germain'),
            jersey_info_t('2025-2026', 2, 'Paris Saint-Germain')
        ),
        2, 2, 181.0, 72.0, 'DROIT',
        NULL, NULL, DATE '2026-06-30', 50000000, 60000000,
        NULL, NULL, NULL, DATE '2026-03-01',
        100, 60, 8, 0, 40, 20, 0, DATE '2026-03-01', 'Négatif'
    )
);

-- 16. Virgil van Dijk (Liverpool, Pays-Bas)
INSERT INTO tab_joueur VALUES (
    Joueur_t(
        16, 'Virgil', 'van Dijk', DATE '1991-07-08',
        (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'NED'),
        'FIFA789012', 'LIC789012', 'Néerlandais, Anglais', '+31712345678',
        'Agent P', '+31798765432', 8000000, 'CD789012', 'Valide', 1, 'O+', 0,
        jersey_history_tab_t(
            jersey_info_t('2024-2025', 4, 'Liverpool'),
            jersey_info_t('2025-2026', 4, 'Liverpool')
        ),
        4, 4, 193.0, 92.0, 'DROIT',
        NULL, NULL, DATE '2025-06-30', 40000000, 50000000,
        NULL, NULL, NULL, DATE '2026-01-20',
        200, 5, 2, 0, 60, 50, 0, DATE '2026-02-20', 'Négatif'
    )
);

-- 17. Rodri (Manchester City, Espagne)
INSERT INTO tab_joueur VALUES (
    Joueur_t(
        17, 'Rodrigo', 'Rodri', DATE '1996-06-22',
        (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'ESP'),
        'FIFA890123', 'LIC890123', 'Espagnol, Anglais', '+34712345678',
        'Agent Q', '+34798765432', 7000000, 'EF890123', 'Valide', 0, 'A+', 0,
        jersey_history_tab_t(
            jersey_info_t('2024-2025', 16, 'Manchester City'),
            jersey_info_t('2025-2026', 16, 'Manchester City')
        ),
        16, 16, 190.0, 82.0, 'DROIT',
        NULL, NULL, DATE '2027-06-30', 80000000, 100000000,
        NULL, NULL, NULL, DATE '2026-02-28',
        180, 10, 2, 0, 80, 70, 0, DATE '2026-02-20', 'Négatif'
    )
);

-- 18. Federico Valverde (Real Madrid, Uruguay)
INSERT INTO tab_joueur VALUES (
    Joueur_t(
        18, 'Federico', 'Valverde', DATE '1998-07-22',
        (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'URU'),
        'FIFA901234', 'LIC901234', 'Espagnol, Anglais', '+598712345678',
        'Agent R', '+598798765432', 6000000, 'GH901234', 'Valide', 0, 'O-', 0,
        jersey_history_tab_t(
            jersey_info_t('2024-2025', 15, 'Real Madrid'),
            jersey_info_t('2025-2026', 15, 'Real Madrid')
        ),
        15, 15, 182.0, 79.0, 'DROIT',
        NULL, NULL, DATE '2028-06-30', 70000000, 80000000,
        NULL, NULL, NULL, DATE '2026-02-20',
        150, 30, 5, 0, 50, 40, 0, DATE '2026-02-20', 'Négatif'
    )
);

COMMIT;

-- Fin du script 16_insert_joueur.sql