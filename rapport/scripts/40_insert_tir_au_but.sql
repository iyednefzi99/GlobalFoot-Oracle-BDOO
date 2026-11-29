-- ============================================================================
-- Réf. : Oracle Corp. (2023) Object-Relational Developer's Guide; Date (2004) Intro. to Database Systems; Booch et al. (2005) UML User Guide.
-- SCRIPT : INSERT — Package 6 : Tir au But (Données réelles 2026)
-- Projet : GlobalFoot
-- Sources : whoscored.com
-- Dépendance : Requiert tab_match, tab_equipe, tab_joueur
-- ============================================================================

SET SERVEROUTPUT ON;

INSERT INTO tab_tir_au_but
SELECT src.obj
FROM (
    SELECT TirAuBut_t(
        101, 120, 2, 50, 11, 0.78, 'Droit', 'Pied droit', 1, 1, 1, 'VALIDE', 0,
        (SELECT REF(m) FROM tab_match m WHERE m.match_id = 1 AND ROWNUM = 1),
        (SELECT REF(eq) FROM tab_equipe eq WHERE eq.nom = 'Real Madrid' AND ROWNUM = 1),
        (SELECT REF(j) FROM tab_joueur j
         WHERE DEREF(j.club_employeur_ref).nom = 'Real Madrid' AND ROWNUM = 1),
        1, 1, 1, 'DOMICILE',
        (SELECT REF(j) FROM tab_joueur j
         WHERE DEREF(j.club_employeur_ref).nom = 'Paris Saint-Germain' AND ROWNUM = 1),
        'Droit', 'Haut droit', 8, 8, 7,
        'Calme', 'But', 'Final'
    ) AS obj FROM dual
    UNION ALL
    SELECT TirAuBut_t(
        102, 120, 2, 50, 11, 0.76, 'Gauche', 'Pied gauche', 1, 1, 0, 'VALIDE', 0,
        (SELECT REF(m) FROM tab_match m WHERE m.match_id = 1 AND ROWNUM = 1),
        (SELECT REF(eq) FROM tab_equipe eq WHERE eq.nom = 'Paris Saint-Germain' AND ROWNUM = 1),
        (SELECT REF(j) FROM tab_joueur j
         WHERE DEREF(j.club_employeur_ref).nom = 'Paris Saint-Germain' AND ROWNUM = 1),
        1, 1, 1, 'EXTERIEUR',
        (SELECT REF(j) FROM tab_joueur j
         WHERE DEREF(j.club_employeur_ref).nom = 'Real Madrid' AND ROWNUM = 1),
        'Gauche', 'Bas gauche', 7, 7, 6,
        'Calme', 'But', 'Final'
    ) FROM dual
    UNION ALL
    SELECT TirAuBut_t(
        103, 120, 2, 50, 11, 0.82, 'Droit', 'Pied droit', 1, 1, 0, 'VALIDE', 0,
        (SELECT REF(m) FROM tab_match m WHERE m.match_id = 1 AND ROWNUM = 1),
        (SELECT REF(eq) FROM tab_equipe eq WHERE eq.nom = 'Real Madrid' AND ROWNUM = 1),
        (SELECT REF(j) FROM tab_joueur j
         WHERE DEREF(j.club_employeur_ref).nom = 'Real Madrid' AND ROWNUM = 1),
        2, 1, 1, 'DOMICILE',
        (SELECT REF(j) FROM tab_joueur j
         WHERE DEREF(j.club_employeur_ref).nom = 'Paris Saint-Germain' AND ROWNUM = 1),
        'Droit', 'Haut gauche', 9, 9, 8,
        'Calme', 'But', 'Final'
    ) FROM dual
    UNION ALL
    SELECT TirAuBut_t(
        104, 120, 2, 50, 11, 0.65, 'Droit', 'Pied droit', 0, 1, 0, 'VALIDE', 0,
        (SELECT REF(m) FROM tab_match m WHERE m.match_id = 1 AND ROWNUM = 1),
        (SELECT REF(eq) FROM tab_equipe eq WHERE eq.nom = 'Paris Saint-Germain' AND ROWNUM = 1),
        (SELECT REF(j) FROM tab_joueur j
         WHERE DEREF(j.club_employeur_ref).nom = 'Paris Saint-Germain' AND ROWNUM = 1),
        2, 0, 1, 'EXTERIEUR',
        (SELECT REF(j) FROM tab_joueur j
         WHERE DEREF(j.club_employeur_ref).nom = 'Real Madrid' AND ROWNUM = 1),
        'Droit', 'Centre', 5, 5, 9,
        'Tendue', 'Arret', 'Final'
    ) FROM dual
    UNION ALL
    SELECT TirAuBut_t(
        105, 120, 2, 50, 11, 0.80, 'Gauche', 'Pied gauche', 1, 1, 1, 'VALIDE', 0,
        (SELECT REF(m) FROM tab_match m WHERE m.match_id = 1 AND ROWNUM = 1),
        (SELECT REF(eq) FROM tab_equipe eq WHERE eq.nom = 'Real Madrid' AND ROWNUM = 1),
        (SELECT REF(j) FROM tab_joueur j
         WHERE DEREF(j.club_employeur_ref).nom = 'Real Madrid' AND ROWNUM = 1),
        3, 1, 1, 'DOMICILE',
        (SELECT REF(j) FROM tab_joueur j
         WHERE DEREF(j.club_employeur_ref).nom = 'Paris Saint-Germain' AND ROWNUM = 1),
        'Gauche', 'Haut droit', 7, 7, 5,
        'Calme', 'But', 'Final'
    ) FROM dual
) src
WHERE NOT EXISTS (
    SELECT 1
    FROM tab_tir_au_but dst
    WHERE dst.evenement_id = src.obj.evenement_id
);

COMMIT;

-- Fin du script 40_insert_tir_au_but.sql