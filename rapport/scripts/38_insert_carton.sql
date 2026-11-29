-- ============================================================================
-- Réf. : Oracle Corp. (2023) Object-Relational Developer's Guide; Date (2004) Intro. to Database Systems; Booch et al. (2005) UML User Guide.
-- SCRIPT : INSERT — Package 6 : Carton (Données réelles 2026)
-- Projet : GlobalFoot
-- Sources : whoscored.com
-- Dépendance : Requiert tab_match, tab_equipe, tab_joueur
-- ============================================================================

SET SERVEROUTPUT ON;

INSERT INTO tab_carton
SELECT src.obj
FROM (
    -- Carton 1: Vinícius Júnior (Real Madrid) - Jaune, 45e minute (Match 1)
    SELECT Carton_t(
        2, 45, 1, 30.1, 40.5, 0.10, 'Jaune', 'Pied droit', 1, 0, 0, 'VALIDE', 0,
        (SELECT REF(m) FROM tab_match m WHERE m.match_id = 1 AND ROWNUM = 1),
        (SELECT REF(eq) FROM tab_equipe eq WHERE eq.nom = 'Real Madrid' AND ROWNUM = 1),
        (SELECT REF(j) FROM tab_joueur j
         WHERE (UPPER(j.nom) LIKE '%VINICIUS%' OR UPPER(j.nom) LIKE '%VINÍCIUS%' OR UPPER(j.prenom) LIKE '%VINICIUS%')
           AND DEREF(j.club_employeur_ref).nom = 'Real Madrid'
           AND ROWNUM = 1),
        0, 'JAUNE', 0, 0, 0, 45, 0, NULL, 1, NULL, NULL
    ) AS obj FROM dual
    UNION ALL
    -- Carton 2: Aurélien Tchouaméni (Real Madrid) - Jaune, 60e minute (Match 1)
    SELECT Carton_t(
        3, 60, 1, 50.0, 60.0, 0.15, 'Jaune', 'Pied droit', 0, 1, 0, 'VALIDE', 0,
        (SELECT REF(m) FROM tab_match m WHERE m.match_id = 1 AND ROWNUM = 1),
        (SELECT REF(eq) FROM tab_equipe eq WHERE eq.nom = 'Real Madrid' AND ROWNUM = 1),
        (SELECT REF(j) FROM tab_joueur j
         WHERE (UPPER(j.nom) LIKE '%TCHOUAMENI%' OR UPPER(j.nom) LIKE '%TCHOUAMÉNI%')
           AND DEREF(j.club_employeur_ref).nom = 'Real Madrid'
           AND ROWNUM = 1),
        0, 'JAUNE', 0, 0, 0, 60, 0, NULL, 1, NULL, NULL
    ) AS obj FROM dual
    UNION ALL
    -- Carton 3: Kylian Mbappé (Real Madrid) - Jaune, 78e minute (Match 1)
    SELECT Carton_t(
        4, 78, 1, 60.0, 35.0, 0.05, 'Jaune', 'Pied droit', 0, 0, 0, 'VALIDE', 0,
        (SELECT REF(m) FROM tab_match m WHERE m.match_id = 1 AND ROWNUM = 1),
        (SELECT REF(eq) FROM tab_equipe eq WHERE eq.nom = 'Real Madrid' AND ROWNUM = 1),
        (SELECT REF(j) FROM tab_joueur j
         WHERE (UPPER(j.nom) LIKE '%MBAPPE%' OR UPPER(j.nom) LIKE '%MBAPPÉ%')
           AND DEREF(j.club_employeur_ref).nom = 'Real Madrid'
           AND ROWNUM = 1),
        0, 'JAUNE', 0, 0, 0, 78, 0, NULL, 1, NULL, NULL
    ) AS obj FROM dual
    UNION ALL
    -- Carton 4: Roberto (Atlético Madrid) - Rouge, 82e minute (Match 2)
    SELECT Carton_t(
        5, 82, 2, 70.0, 45.0, 0.30, 'ROUGE', 'Pied droit', 0, 1, 1, 'VALIDE', 1,
        (SELECT REF(m) FROM tab_match m WHERE m.match_id = 2 AND ROWNUM = 1),
        (SELECT REF(eq) FROM tab_equipe eq WHERE eq.nom LIKE '%Atlético%' AND ROWNUM = 1),
        (SELECT REF(j) FROM tab_joueur j
         WHERE UPPER(j.nom) LIKE '%ROBERTO%'
           AND DEREF(j.club_employeur_ref).nom LIKE '%Atlético%'
           AND ROWNUM = 1),
        1, 'ROUGE', 0, 0, 3, 82, 1, 'REJETE', 3, DATE '2026-10-16', DATE '2026-11-06'
    ) AS obj FROM dual
    UNION ALL
    -- Carton 5: Rodrygo (Real Madrid) - Jaune, 89e minute (Match 1)
    SELECT Carton_t(
        6, 89, 1, 75.0, 25.0, 0.02, 'Jaune', 'Pied droit', 0, 0, 0, 'VALIDE', 0,
        (SELECT REF(m) FROM tab_match m WHERE m.match_id = 1 AND ROWNUM = 1),
        (SELECT REF(eq) FROM tab_equipe eq WHERE eq.nom = 'Real Madrid' AND ROWNUM = 1),
        (SELECT REF(j) FROM tab_joueur j
         WHERE UPPER(j.nom) LIKE '%RODRYGO%'
           AND DEREF(j.club_employeur_ref).nom = 'Real Madrid'
           AND ROWNUM = 1),
        0, 'JAUNE', 0, 0, 0, 89, 0, NULL, 1, NULL, NULL
    ) AS obj FROM dual
) src
WHERE NOT EXISTS (
    SELECT 1
    FROM tab_carton dst
    WHERE dst.evenement_id = src.obj.evenement_id
);

COMMIT;

-- Fin du script 38_insert_carton.sql