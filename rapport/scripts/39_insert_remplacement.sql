-- ============================================================================
-- Réf. : Oracle Corp. (2023) Object-Relational Developer's Guide; Date (2004) Intro. to Database Systems; Booch et al. (2005) UML User Guide.
-- SCRIPT : INSERT — Package 6 : Remplacement (Données réelles 2026)
-- Projet : GlobalFoot
-- Sources : whoscored.com
-- Dépendance : Requiert tab_match, tab_equipe, tab_joueur
-- ============================================================================

SET SERVEROUTPUT ON;

INSERT INTO tab_remplacement
SELECT src.obj
FROM (
    -- Remplacement 1: Entrée de Rodrygo (Real Madrid), 70e minute (Match 1)
    SELECT Remplacement_t(
        3, 70, 2, 55.0, 45.0, NULL, NULL, NULL, NULL, NULL, 0, 'VALIDE', 0,
        (SELECT REF(m) FROM tab_match m WHERE m.match_id = 1 AND ROWNUM = 1),
        (SELECT REF(eq) FROM tab_equipe eq WHERE eq.nom = 'Real Madrid' AND ROWNUM = 1),
        (SELECT REF(j) FROM tab_joueur j
         WHERE UPPER(j.nom) LIKE '%RODRYGO%'
           AND DEREF(j.club_employeur_ref).nom = 'Real Madrid'
           AND ROWNUM = 1),
        'ENTREE',
        (SELECT REF(j) FROM tab_joueur j
         WHERE UPPER(j.nom) LIKE '%RODRYGO%'
           AND DEREF(j.club_employeur_ref).nom = 'Real Madrid'
           AND ROWNUM = 1),
        (SELECT REF(j) FROM tab_joueur j
         WHERE (UPPER(j.nom) LIKE '%MBAPPE%' OR UPPER(j.nom) LIKE '%MBAPPÉ%')
           AND DEREF(j.club_employeur_ref).nom = 'Real Madrid'
           AND ROWNUM = 1),
        'TACTICAL', 'Renfort offensif', NULL, NULL, NULL, 0, 8, 1
    ) AS obj FROM dual
    UNION ALL
    -- Remplacement 2: Sortie de Mbappé (Real Madrid), 70e minute (Match 1)
    SELECT Remplacement_t(
        4, 70, 2, 55.0, 45.0, NULL, NULL, NULL, NULL, NULL, 0, 'VALIDE', 0,
        (SELECT REF(m) FROM tab_match m WHERE m.match_id = 1 AND ROWNUM = 1),
        (SELECT REF(eq) FROM tab_equipe eq WHERE eq.nom = 'Real Madrid' AND ROWNUM = 1),
        (SELECT REF(j) FROM tab_joueur j
         WHERE (UPPER(j.nom) LIKE '%MBAPPE%' OR UPPER(j.nom) LIKE '%MBAPPÉ%')
           AND DEREF(j.club_employeur_ref).nom = 'Real Madrid'
           AND ROWNUM = 1),
        'SORTIE',
        (SELECT REF(j) FROM tab_joueur j
         WHERE UPPER(j.nom) LIKE '%RODRYGO%'
           AND DEREF(j.club_employeur_ref).nom = 'Real Madrid'
           AND ROWNUM = 1),
        (SELECT REF(j) FROM tab_joueur j
         WHERE (UPPER(j.nom) LIKE '%MBAPPE%' OR UPPER(j.nom) LIKE '%MBAPPÉ%')
           AND DEREF(j.club_employeur_ref).nom = 'Real Madrid'
           AND ROWNUM = 1),
        'TACTICAL', 'Rotation offensive', NULL, NULL, NULL, 0, 8, 1
    ) AS obj FROM dual
    UNION ALL
    -- Remplacement 3: Entrée de Ceballos (Real Madrid), 85e minute (Match 1)
    SELECT Remplacement_t(
        5, 85, 2, 48.0, 50.0, NULL, NULL, NULL, NULL, NULL, 0, 'VALIDE', 0,
        (SELECT REF(m) FROM tab_match m WHERE m.match_id = 1 AND ROWNUM = 1),
        (SELECT REF(eq) FROM tab_equipe eq WHERE eq.nom = 'Real Madrid' AND ROWNUM = 1),
        (SELECT REF(j) FROM tab_joueur j
         WHERE UPPER(j.nom) LIKE '%CEBALLOS%'
           AND DEREF(j.club_employeur_ref).nom = 'Real Madrid'
           AND ROWNUM = 1),
        'ENTREE',
        (SELECT REF(j) FROM tab_joueur j
         WHERE UPPER(j.nom) LIKE '%CEBALLOS%'
           AND DEREF(j.club_employeur_ref).nom = 'Real Madrid'
           AND ROWNUM = 1),
        (SELECT REF(j) FROM tab_joueur j
         WHERE (UPPER(j.nom) LIKE '%MODRIC%' OR UPPER(j.nom) LIKE '%MODRIĆ%')
           AND DEREF(j.club_employeur_ref).nom = 'Real Madrid'
           AND ROWNUM = 1),
        'TACTICAL', 'Contrôle du milieu', NULL, NULL, NULL, 0, 10, 2
    ) AS obj FROM dual
    UNION ALL
    -- Remplacement 4: Sortie de Modrić (Real Madrid), 85e minute (Match 1)
    SELECT Remplacement_t(
        6, 85, 2, 48.0, 50.0, NULL, NULL, NULL, NULL, NULL, 0, 'VALIDE', 0,
        (SELECT REF(m) FROM tab_match m WHERE m.match_id = 1 AND ROWNUM = 1),
        (SELECT REF(eq) FROM tab_equipe eq WHERE eq.nom = 'Real Madrid' AND ROWNUM = 1),
        (SELECT REF(j) FROM tab_joueur j
         WHERE (UPPER(j.nom) LIKE '%MODRIC%' OR UPPER(j.nom) LIKE '%MODRIĆ%')
           AND DEREF(j.club_employeur_ref).nom = 'Real Madrid'
           AND ROWNUM = 1),
        'SORTIE',
        (SELECT REF(j) FROM tab_joueur j
         WHERE UPPER(j.nom) LIKE '%CEBALLOS%'
           AND DEREF(j.club_employeur_ref).nom = 'Real Madrid'
           AND ROWNUM = 1),
        (SELECT REF(j) FROM tab_joueur j
         WHERE (UPPER(j.nom) LIKE '%MODRIC%' OR UPPER(j.nom) LIKE '%MODRIĆ%')
           AND DEREF(j.club_employeur_ref).nom = 'Real Madrid'
           AND ROWNUM = 1),
        'TACTICAL', 'Fin de match', NULL, NULL, NULL, 0, 10, 2
    ) AS obj FROM dual
    UNION ALL
    -- Remplacement 5: Entrée de Barcola (PSG), 65e minute (Match 1)
    SELECT Remplacement_t(
        7, 65, 2, 60.0, 40.0, NULL, NULL, NULL, NULL, NULL, 0, 'VALIDE', 0,
        (SELECT REF(m) FROM tab_match m WHERE m.match_id = 1 AND ROWNUM = 1),
        (SELECT REF(eq) FROM tab_equipe eq WHERE eq.nom = 'Paris Saint-Germain' AND ROWNUM = 1),
        (SELECT REF(j) FROM tab_joueur j
         WHERE UPPER(j.nom) LIKE '%BARCOLA%'
           AND DEREF(j.club_employeur_ref).nom = 'Paris Saint-Germain'
           AND ROWNUM = 1),
        'ENTREE',
        (SELECT REF(j) FROM tab_joueur j
         WHERE UPPER(j.nom) LIKE '%BARCOLA%'
           AND DEREF(j.club_employeur_ref).nom = 'Paris Saint-Germain'
           AND ROWNUM = 1),
        (SELECT REF(j) FROM tab_joueur j
         WHERE (UPPER(j.nom) LIKE '%DEMBELE%' OR UPPER(j.nom) LIKE '%DEMBÉLÉ%')
           AND DEREF(j.club_employeur_ref).nom = 'Paris Saint-Germain'
           AND ROWNUM = 1),
        'TACTICAL', 'Vitesse sur l''aile', NULL, NULL, NULL, 0, 7, 1
    ) AS obj FROM dual
    UNION ALL
    -- Remplacement 6: Sortie de Dembélé (PSG), 65e minute (Match 1)
    SELECT Remplacement_t(
        8, 65, 2, 60.0, 40.0, NULL, NULL, NULL, NULL, NULL, 0, 'VALIDE', 0,
        (SELECT REF(m) FROM tab_match m WHERE m.match_id = 1 AND ROWNUM = 1),
        (SELECT REF(eq) FROM tab_equipe eq WHERE eq.nom = 'Paris Saint-Germain' AND ROWNUM = 1),
        (SELECT REF(j) FROM tab_joueur j
         WHERE (UPPER(j.nom) LIKE '%DEMBELE%' OR UPPER(j.nom) LIKE '%DEMBÉLÉ%')
           AND DEREF(j.club_employeur_ref).nom = 'Paris Saint-Germain'
           AND ROWNUM = 1),
        'SORTIE',
        (SELECT REF(j) FROM tab_joueur j
         WHERE UPPER(j.nom) LIKE '%BARCOLA%'
           AND DEREF(j.club_employeur_ref).nom = 'Paris Saint-Germain'
           AND ROWNUM = 1),
        (SELECT REF(j) FROM tab_joueur j
         WHERE (UPPER(j.nom) LIKE '%DEMBELE%' OR UPPER(j.nom) LIKE '%DEMBÉLÉ%')
           AND DEREF(j.club_employeur_ref).nom = 'Paris Saint-Germain'
           AND ROWNUM = 1),
        'TACTICAL', 'Changement tactique', NULL, NULL, NULL, 0, 7, 1
    ) AS obj FROM dual
    UNION ALL
    -- Remplacement 7: Sortie de Kolo Muani (PSG), 75e minute (Blessure, Match 1)
    SELECT Remplacement_t(
        9, 75, 2, 52.0, 38.0, NULL, NULL, NULL, NULL, NULL, 0, 'VALIDE', 0,
        (SELECT REF(m) FROM tab_match m WHERE m.match_id = 1 AND ROWNUM = 1),
        (SELECT REF(eq) FROM tab_equipe eq WHERE eq.nom = 'Paris Saint-Germain' AND ROWNUM = 1),
        (SELECT REF(j) FROM tab_joueur j
         WHERE UPPER(j.nom) LIKE '%KOLO MUANI%'
           AND DEREF(j.club_employeur_ref).nom = 'Paris Saint-Germain'
           AND ROWNUM = 1),
        'SORTIE',
        (SELECT REF(j) FROM tab_joueur j
         WHERE UPPER(j.nom) LIKE '%ASENSIO%'
           AND DEREF(j.club_employeur_ref).nom = 'Paris Saint-Germain'
           AND ROWNUM = 1),
        (SELECT REF(j) FROM tab_joueur j
         WHERE UPPER(j.nom) LIKE '%KOLO MUANI%'
           AND DEREF(j.club_employeur_ref).nom = 'Paris Saint-Germain'
           AND ROWNUM = 1),
        'INJURY', 'Douleur à la cuisse', 'Elongation', 'Modérée',
        DATE '2026-10-22', 1, 6, 2
    ) AS obj FROM dual
    UNION ALL
    -- Remplacement 8: Entrée de Asensio (PSG), 75e minute (Match 1)
    SELECT Remplacement_t(
        10, 75, 2, 52.0, 38.0, NULL, NULL, NULL, NULL, NULL, 0, 'VALIDE', 0,
        (SELECT REF(m) FROM tab_match m WHERE m.match_id = 1 AND ROWNUM = 1),
        (SELECT REF(eq) FROM tab_equipe eq WHERE eq.nom = 'Paris Saint-Germain' AND ROWNUM = 1),
        (SELECT REF(j) FROM tab_joueur j
         WHERE UPPER(j.nom) LIKE '%ASENSIO%'
           AND DEREF(j.club_employeur_ref).nom = 'Paris Saint-Germain'
           AND ROWNUM = 1),
        'ENTREE',
        (SELECT REF(j) FROM tab_joueur j
         WHERE UPPER(j.nom) LIKE '%ASENSIO%'
           AND DEREF(j.club_employeur_ref).nom = 'Paris Saint-Germain'
           AND ROWNUM = 1),
        (SELECT REF(j) FROM tab_joueur j
         WHERE UPPER(j.nom) LIKE '%KOLO MUANI%'
           AND DEREF(j.club_employeur_ref).nom = 'Paris Saint-Germain'
           AND ROWNUM = 1),
        'INJURY', 'Remplacement sur blessure', 'Elongation', 'Modérée',
        DATE '2026-10-22', 1, 6, 2
    ) AS obj FROM dual
) src
WHERE NOT EXISTS (
    SELECT 1
    FROM tab_remplacement dst
    WHERE dst.evenement_id = src.obj.evenement_id
);

COMMIT;

-- Fin du script 39_insert_remplacement.sql