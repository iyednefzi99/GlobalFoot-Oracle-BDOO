-- ============================================================================
-- Réf. : Oracle Corp. (2023) Object-Relational Developer's Guide; Date (2004) Intro. to Database Systems; Booch et al. (2005) UML User Guide.
-- SCRIPT : INSERT — Package 7 : Pari Combiné (Données réelles 2026)
-- Projet : GlobalFoot
-- Sources : winamax.fr, betclic.fr
-- Dépendance : Requiert tab_personne (Joueur), tab_match
-- ============================================================================

SET SERVEROUTPUT ON;

-- 1. Insertion idempotente des paris combinés (1 à 5)
INSERT INTO tab_pari_combine
SELECT src.obj
FROM (
    SELECT PariCombine_t(
        1,
        (SELECT REF(p) FROM tab_personne p WHERE p.personne_id = 1 AND ROWNUM = 1),
        TIMESTAMP '2026-10-15 20:00:00', 50.00, 12.50, 625.00,
        3, 'EN COURS', NULL
    ) AS obj FROM dual
    UNION ALL
    SELECT PariCombine_t(
        2,
        (SELECT REF(p) FROM tab_personne p WHERE p.personne_id = 2 AND ROWNUM = 1),
        TIMESTAMP '2026-10-15 20:00:00', 100.00, 25.00, 2500.00,
        4, 'PERDU', NULL
    ) AS obj FROM dual
    UNION ALL
    SELECT PariCombine_t(
        3,
        (SELECT REF(p) FROM tab_personne p WHERE p.personne_id = 3 AND ROWNUM = 1),
        TIMESTAMP '2026-10-15 20:00:00', 25.00, 8.00, 200.00,
        2, 'GAGNE', DATE '2026-10-15'
    ) AS obj FROM dual
    UNION ALL
    SELECT PariCombine_t(
        4,
        (SELECT REF(p) FROM tab_personne p WHERE p.personne_id = 4 AND ROWNUM = 1),
        TIMESTAMP '2026-10-29 20:00:00', 75.00, 18.00, 1350.00,
        3, 'EN COURS', NULL
    ) AS obj FROM dual
    UNION ALL
    SELECT PariCombine_t(
        5,
        (SELECT REF(p) FROM tab_personne p WHERE p.personne_id = 5 AND ROWNUM = 1),
        TIMESTAMP '2026-10-29 20:00:00', 200.00, 45.00, 9000.00,
        5, 'EN COURS', NULL
    ) AS obj FROM dual
) src
WHERE NOT EXISTS (
    SELECT 1
    FROM tab_pari_combine dst
    WHERE dst.pari_id = src.obj.pari_id
);

-- 2. Rattachement de joueur_ref si les lignes 1 à 5 existaient déjà avec REF NULL
UPDATE tab_pari_combine pc
SET joueur_ref = (
        SELECT REF(p)
        FROM tab_personne p
        WHERE p.personne_id = pc.pari_id
          AND ROWNUM = 1
    )
WHERE pc.pari_id BETWEEN 1 AND 5
  AND pc.joueur_ref IS NULL;

COMMIT;

-- Fin du script 47_insert_pari_combine.sql