-- ============================================================================
-- Réf. : Oracle Corp. (2023) Object-Relational Developer's Guide; Date (2004) Intro. to Database Systems; Booch et al. (2005) UML User Guide.
-- SCRIPT : INSERT — Package 6 : But (Données réelles 2026)
-- Projet : GlobalFoot
-- Sources : whoscored.com, fbref.com
-- Dépendance : Requiert tab_match, tab_equipe, tab_joueur
-- ============================================================================

SET SERVEROUTPUT ON;

INSERT INTO tab_but
SELECT src.obj
FROM (
    -- But 1: Mbappé (Real Madrid) vs PSG, 23e minute, 1ère mi-temps (Match 1)
    SELECT But_t(
        1, 23, 1, 45.5, 30.2, 0.45, 'Pied droit', 'Pied droit', 1, 1, 1, 'VALIDE', 0,
        (SELECT REF(m) FROM tab_match m WHERE m.match_id = 1 AND ROWNUM = 1),
        (SELECT REF(eq) FROM tab_equipe eq WHERE eq.nom = 'Real Madrid' AND ROWNUM = 1),
        (SELECT REF(j) FROM tab_joueur j
         WHERE (UPPER(j.nom) LIKE '%MBAPPE%' OR UPPER(j.nom) LIKE '%MBAPPÉ%')
           AND DEREF(j.club_employeur_ref).nom = 'Real Madrid'
           AND ROWNUM = 1),
        'Jeu ouvert', 'But marqué en première mi-temps', 18.5, 0.92, 0.45,
        'Pied droit', 'Passe clé', 'Ouverture du score', 'Célébration danse', NULL, 0, 1, NULL
    ) AS obj FROM dual
    UNION ALL
    -- But 2: Kolo Muani (PSG) vs Real Madrid, 45e minute, 1ère mi-temps (Match 1)
    SELECT But_t(
        2, 45, 1, 30.1, 40.5, 0.10, 'Pied gauche', 'Pied gauche', 1, 0, 0, 'VALIDE', 0,
        (SELECT REF(m) FROM tab_match m WHERE m.match_id = 1 AND ROWNUM = 1),
        (SELECT REF(eq) FROM tab_equipe eq WHERE eq.nom = 'Paris Saint-Germain' AND ROWNUM = 1),
        (SELECT REF(j) FROM tab_joueur j
         WHERE UPPER(j.nom) LIKE '%KOLO MUANI%'
           AND DEREF(j.club_employeur_ref).nom = 'Paris Saint-Germain'
           AND ROWNUM = 1),
        'Contre-attaque', 'Égalisation en fin de mi-temps', 14.0, 0.85, 0.10,
        'Pied gauche', 'Passe en profondeur', 'Égalisation', 'Célébration glissade', NULL, 0, 0, NULL
    ) AS obj FROM dual
    UNION ALL
    -- But 3: Haaland (Man City) vs Liverpool, 12e minute, 1ère mi-temps (Match 3)
    SELECT But_t(
        3, 12, 1, 25.0, 20.0, 0.85, 'Tête', 'Tête', 1, 1, 1, 'VALIDE', 0,
        (SELECT REF(m) FROM tab_match m WHERE m.match_id = 3 AND ROWNUM = 1),
        (SELECT REF(eq) FROM tab_equipe eq WHERE eq.nom = 'Manchester City' AND ROWNUM = 1),
        (SELECT REF(j) FROM tab_joueur j
         WHERE UPPER(j.nom) LIKE '%HAALAND%'
           AND DEREF(j.club_employeur_ref).nom = 'Manchester City'
           AND ROWNUM = 1),
        'Contre-attaque', 'Ouverture du score', 6.5, 0.95, 0.85,
        'Tête', 'Centre', 'Ouverture du score', 'Célébration poing fermé', NULL, 0, 0, NULL
    ) AS obj FROM dual
    UNION ALL
    -- But 4: Salah (Liverpool) vs Man City, 28e minute, 1ère mi-temps (Match 3)
    SELECT But_t(
        4, 28, 1, 35.0, 15.0, 0.65, 'Pied gauche', 'Pied gauche', 1, 0, 0, 'VALIDE', 0,
        (SELECT REF(m) FROM tab_match m WHERE m.match_id = 3 AND ROWNUM = 1),
        (SELECT REF(eq) FROM tab_equipe eq WHERE eq.nom = 'Liverpool' AND ROWNUM = 1),
        (SELECT REF(j) FROM tab_joueur j
         WHERE UPPER(j.nom) LIKE '%SALAH%'
           AND DEREF(j.club_employeur_ref).nom = 'Liverpool'
           AND ROWNUM = 1),
        'Jeu ouvert', 'Égalisation', 16.0, 0.88, 0.65,
        'Pied gauche', 'Passe courte', 'Égalisation', 'Célébration course', NULL, 0, 0, NULL
    ) AS obj FROM dual
    UNION ALL
    -- But 5: Haaland (Man City) vs Liverpool, 55e minute, 2ème mi-temps (Match 3)
    SELECT But_t(
        5, 55, 2, 55.5, 10.0, 0.75, 'Pied droit', 'Pied droit', 1, 1, 1, 'VALIDE', 0,
        (SELECT REF(m) FROM tab_match m WHERE m.match_id = 3 AND ROWNUM = 1),
        (SELECT REF(eq) FROM tab_equipe eq WHERE eq.nom = 'Manchester City' AND ROWNUM = 1),
        (SELECT REF(j) FROM tab_joueur j
         WHERE UPPER(j.nom) LIKE '%HAALAND%'
           AND DEREF(j.club_employeur_ref).nom = 'Manchester City'
           AND ROWNUM = 1),
        'Jeu ouvert', 'But de la victoire', 9.0, 0.91, 0.75,
        'Pied droit', 'Passe clé', 'But de la victoire', 'Célébration méditation', NULL, 0, 0, NULL
    ) AS obj FROM dual
    UNION ALL
    -- But 6: Salah (Liverpool) vs Man City, 68e minute, 2ème mi-temps (Match 3)
    SELECT But_t(
        6, 68, 2, 40.0, 5.0, 0.90, 'Pied droit', 'Pied droit', 1, 0, 0, 'VALIDE', 0,
        (SELECT REF(m) FROM tab_match m WHERE m.match_id = 3 AND ROWNUM = 1),
        (SELECT REF(eq) FROM tab_equipe eq WHERE eq.nom = 'Liverpool' AND ROWNUM = 1),
        (SELECT REF(j) FROM tab_joueur j
         WHERE UPPER(j.nom) LIKE '%SALAH%'
           AND DEREF(j.club_employeur_ref).nom = 'Liverpool'
           AND ROWNUM = 1),
        'Contre-attaque', 'Égalisation', 7.5, 0.94, 0.90,
        'Pied droit', 'Passe en profondeur', 'Égalisation', 'Célébration doigt sur les lèvres', NULL, 0, 0, NULL
    ) AS obj FROM dual
) src
WHERE NOT EXISTS (
    SELECT 1
    FROM tab_but dst
    WHERE dst.evenement_id = src.obj.evenement_id
);

COMMIT;

-- Fin du script 37_insert_but.sql