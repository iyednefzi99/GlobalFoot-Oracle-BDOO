-- ============================================================================
-- Réf. : Oracle Corp. (2023) Object-Relational Developer's Guide; Date (2004) Intro. to Database Systems; Booch et al. (2005) UML User Guide.
-- SCRIPT : INSERT — Package 6 : Action Tactique (Données réelles 2026)
-- Projet : GlobalFoot
-- Sources : understat.com, statsbomb.com
-- Dépendance : Requiert tab_match, tab_equipe
-- ============================================================================

SET SERVEROUTPUT ON;

-- 1. Insertion idempotente des actions tactiques (1 à 6)
INSERT INTO tab_action_tactique
SELECT src.obj
FROM (
    SELECT ActionTactique_t(
        1,
        (SELECT REF(m) FROM tab_match m WHERE m.match_id = 1 AND ROWNUM = 1),
        (SELECT REF(eq) FROM tab_equipe eq WHERE eq.nom = 'Real Madrid' AND ROWNUM = 1),
        'PRESSING', 23, 45, 'Axe milieu', 'Récupération', 'Mbappé, Vinícius, Mané'
    ) AS obj FROM dual
    UNION ALL
    SELECT ActionTactique_t(
        2,
        (SELECT REF(m) FROM tab_match m WHERE m.match_id = 1 AND ROWNUM = 1),
        (SELECT REF(eq) FROM tab_equipe eq WHERE eq.nom = 'Real Madrid' AND ROWNUM = 1),
        'CONTRE-ATTAQUE', 45, 12, 'Côté droit', 'But', 'Vinícius, Mbappé'
    ) AS obj FROM dual
    UNION ALL
    SELECT ActionTactique_t(
        3,
        (SELECT REF(m) FROM tab_match m WHERE m.match_id = 1 AND ROWNUM = 1),
        (SELECT REF(eq) FROM tab_equipe eq WHERE eq.nom = 'Paris Saint-Germain' AND ROWNUM = 1),
        'POSSESSION', 60, 180, 'Axe défensive', 'Maintien', 'Tous les joueurs'
    ) AS obj FROM dual
    UNION ALL
    SELECT ActionTactique_t(
        4,
        (SELECT REF(m) FROM tab_match m WHERE m.match_id = 3 AND ROWNUM = 1),
        (SELECT REF(eq) FROM tab_equipe eq WHERE eq.nom = 'Manchester City' AND ROWNUM = 1),
        'CONTRE-ATTAQUE', 55, 8, 'Côté gauche', 'But', 'Haaland, De Bruyne'
    ) AS obj FROM dual
    UNION ALL
    SELECT ActionTactique_t(
        5,
        (SELECT REF(m) FROM tab_match m WHERE m.match_id = 3 AND ROWNUM = 1),
        (SELECT REF(eq) FROM tab_equipe eq WHERE eq.nom = 'Liverpool' AND ROWNUM = 1),
        'BLOC BAS', 70, 60, 'Zone défensive', 'Défense', 'Défenseurs et milieu'
    ) AS obj FROM dual
    UNION ALL
    SELECT ActionTactique_t(
        6,
        (SELECT REF(m) FROM tab_match m WHERE m.match_id = 3 AND ROWNUM = 1),
        (SELECT REF(eq) FROM tab_equipe eq WHERE eq.nom = 'Manchester City' AND ROWNUM = 1),
        'TRANSITION', 85, 20, 'Axe milieu', 'Perte de balle', 'Milieux de terrain'
    ) AS obj FROM dual
) src
WHERE NOT EXISTS (
    SELECT 1
    FROM tab_action_tactique dst
    WHERE dst.action_id = src.obj.action_id
);

-- 2. Rattachement des REF si les lignes 1 à 6 existaient déjà avec REF NULL
UPDATE tab_action_tactique a
SET match_ref = (
        SELECT REF(m) FROM tab_match m
        WHERE m.match_id = CASE WHEN a.action_id <= 3 THEN 1 ELSE 3 END
          AND ROWNUM = 1
    ),
    equipe_ref = (
        SELECT REF(eq) FROM tab_equipe eq
        WHERE ROWNUM = 1 AND (
            (a.action_id IN (1, 2) AND eq.nom = 'Real Madrid') OR
            (a.action_id = 3 AND eq.nom = 'Paris Saint-Germain') OR
            (a.action_id IN (4, 6) AND eq.nom = 'Manchester City') OR
            (a.action_id = 5 AND eq.nom = 'Liverpool')
        )
    )
WHERE a.action_id BETWEEN 1 AND 6
  AND (a.match_ref IS NULL OR a.equipe_ref IS NULL);

COMMIT;

-- Fin du script 42_insert_action_tactique.sql