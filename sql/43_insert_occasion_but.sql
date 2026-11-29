-- ============================================================================
-- Réf. : Oracle Corp. (2023) Object-Relational Developer's Guide; Date (2004) Intro. to Database Systems; Booch et al. (2005) UML User Guide.
-- SCRIPT : INSERT — Package 6 : Occasion But (Données réelles 2026)
-- Projet : GlobalFoot
-- Sources : understat.com
-- Dépendance : Requiert tab_match, tab_equipe, tab_joueur
-- ============================================================================

SET SERVEROUTPUT ON;

-- 1. Insertion idempotente des occasions de but (1 à 8)
INSERT INTO tab_occasion_but
SELECT src.obj
FROM (
    SELECT OccasionBut_t(
        1,
        (SELECT REF(m) FROM tab_match m WHERE m.match_id = 1 AND ROWNUM = 1),
        (SELECT REF(eq) FROM tab_equipe eq WHERE eq.nom = 'Real Madrid' AND ROWNUM = 1),
        (SELECT REF(j) FROM tab_joueur j
         WHERE (UPPER(j.nom) LIKE '%MBAPPE%' OR UPPER(j.nom) LIKE '%MBAPPÉ%')
           AND ROWNUM = 1),
        15, 0.45, 'Face au gardien', 'BUT', NULL
    ) AS obj FROM dual
    UNION ALL
    SELECT OccasionBut_t(
        2,
        (SELECT REF(m) FROM tab_match m WHERE m.match_id = 1 AND ROWNUM = 1),
        (SELECT REF(eq) FROM tab_equipe eq WHERE eq.nom = 'Paris Saint-Germain' AND ROWNUM = 1),
        (SELECT REF(j) FROM tab_joueur j
         WHERE UPPER(j.nom) LIKE '%KOLO MUANI%'
           AND ROWNUM = 1),
        30, 0.15, 'Hors de la surface', 'À CÔTÉ', NULL
    ) AS obj FROM dual
    UNION ALL
    SELECT OccasionBut_t(
        3,
        (SELECT REF(m) FROM tab_match m WHERE m.match_id = 1 AND ROWNUM = 1),
        (SELECT REF(eq) FROM tab_equipe eq WHERE eq.nom = 'Real Madrid' AND ROWNUM = 1),
        (SELECT REF(j) FROM tab_joueur j
         WHERE (UPPER(j.nom) LIKE '%VINICIUS%' OR UPPER(j.nom) LIKE '%VINÍCIUS%' OR UPPER(j.prenom) LIKE '%VINICIUS%')
           AND ROWNUM = 1),
        65, 0.80, 'Dans la surface', 'ARRÊT DU GARDIEN', NULL
    ) AS obj FROM dual
    UNION ALL
    SELECT OccasionBut_t(
        4,
        (SELECT REF(m) FROM tab_match m WHERE m.match_id = 1 AND ROWNUM = 1),
        (SELECT REF(eq) FROM tab_equipe eq WHERE eq.nom = 'Paris Saint-Germain' AND ROWNUM = 1),
        (SELECT REF(j) FROM tab_joueur j
         WHERE (UPPER(j.nom) LIKE '%DEMBELE%' OR UPPER(j.nom) LIKE '%DEMBÉLÉ%')
           AND ROWNUM = 1),
        80, 0.90, 'Face au gardien', 'SUR LE POTEAU', NULL
    ) AS obj FROM dual
    UNION ALL
    SELECT OccasionBut_t(
        5,
        (SELECT REF(m) FROM tab_match m WHERE m.match_id = 3 AND ROWNUM = 1),
        (SELECT REF(eq) FROM tab_equipe eq WHERE eq.nom = 'Manchester City' AND ROWNUM = 1),
        (SELECT REF(j) FROM tab_joueur j
         WHERE UPPER(j.nom) LIKE '%HAALAND%'
           AND ROWNUM = 1),
        12, 0.85, 'Dans la surface', 'BUT', NULL
    ) AS obj FROM dual
    UNION ALL
    SELECT OccasionBut_t(
        6,
        (SELECT REF(m) FROM tab_match m WHERE m.match_id = 3 AND ROWNUM = 1),
        (SELECT REF(eq) FROM tab_equipe eq WHERE eq.nom = 'Liverpool' AND ROWNUM = 1),
        (SELECT REF(j) FROM tab_joueur j
         WHERE UPPER(j.nom) LIKE '%SALAH%'
           AND ROWNUM = 1),
        28, 0.65, 'Hors de la surface', 'BUT', NULL
    ) AS obj FROM dual
    UNION ALL
    SELECT OccasionBut_t(
        7,
        (SELECT REF(m) FROM tab_match m WHERE m.match_id = 3 AND ROWNUM = 1),
        (SELECT REF(eq) FROM tab_equipe eq WHERE eq.nom = 'Manchester City' AND ROWNUM = 1),
        (SELECT REF(j) FROM tab_joueur j
         WHERE UPPER(j.nom) LIKE '%HAALAND%'
           AND ROWNUM = 1),
        55, 0.75, 'Dans la surface', 'BUT', NULL
    ) AS obj FROM dual
    UNION ALL
    SELECT OccasionBut_t(
        8,
        (SELECT REF(m) FROM tab_match m WHERE m.match_id = 3 AND ROWNUM = 1),
        (SELECT REF(eq) FROM tab_equipe eq WHERE eq.nom = 'Liverpool' AND ROWNUM = 1),
        (SELECT REF(j) FROM tab_joueur j
         WHERE UPPER(j.nom) LIKE '%SALAH%'
           AND ROWNUM = 1),
        68, 0.90, 'Dans la surface', 'BUT', NULL
    ) AS obj FROM dual
) src
WHERE NOT EXISTS (
    SELECT 1
    FROM tab_occasion_but dst
    WHERE dst.occasion_id = src.obj.occasion_id
);

-- 2. Rattachement de match_ref et equipe_ref si les lignes 1 à 8 existaient déjà à NULL
UPDATE tab_occasion_but o
SET match_ref = (
        SELECT REF(m) FROM tab_match m
        WHERE m.match_id = CASE WHEN o.occasion_id <= 4 THEN 1 ELSE 3 END
          AND ROWNUM = 1
    ),
    equipe_ref = (
        SELECT REF(eq) FROM tab_equipe eq
        WHERE ROWNUM = 1 AND (
            (o.occasion_id IN (1, 3) AND eq.nom = 'Real Madrid') OR
            (o.occasion_id IN (2, 4) AND eq.nom = 'Paris Saint-Germain') OR
            (o.occasion_id IN (5, 7) AND eq.nom = 'Manchester City') OR
            (o.occasion_id IN (6, 8) AND eq.nom = 'Liverpool')
        )
    )
WHERE o.occasion_id BETWEEN 1 AND 8
  AND (o.match_ref IS NULL OR o.equipe_ref IS NULL);

COMMIT;

-- Fin du script 43_insert_occasion_but.sql
SELECT occasion_id,
       DEREF(match_ref).match_id AS match_id,
       DEREF(equipe_ref).nom AS equipe,
       minute,
       xg,
       resultat
FROM tab_occasion_but
ORDER BY occasion_id;