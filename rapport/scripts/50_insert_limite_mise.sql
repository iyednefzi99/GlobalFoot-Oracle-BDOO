-- ============================================================================
-- Réf. : Oracle Corp. (2023) Object-Relational Developer's Guide; Date (2004) Intro. to Database Systems; Booch et al. (2005) UML User Guide.
-- SCRIPT : INSERT — Package 7 : Limite Mise (Données réelles)
-- Projet : GlobalFoot
-- Sources : sites officiels des bookmakers
-- Dépendance : Requiert tab_bookmaker, tab_marche_pari
-- ============================================================================

SET SERVEROUTPUT ON;

-- 1. Insertion idempotente des limites de mise (1 à 5)
INSERT INTO tab_limite_mise
SELECT src.obj
FROM (
    SELECT LimiteMise_t(
        1,
        (SELECT REF(b) FROM tab_bookmaker b WHERE b.nom = 'Winamax' AND ROWNUM = 1),
        (SELECT REF(mp) FROM tab_marche_pari mp WHERE mp.code = '1X2' AND ROWNUM = 1),
        0.10, 50000.00, DATE '2026-10-15'
    ) AS obj FROM dual
    UNION ALL
    SELECT LimiteMise_t(
        2,
        (SELECT REF(b) FROM tab_bookmaker b WHERE b.nom = 'Winamax' AND ROWNUM = 1),
        (SELECT REF(mp) FROM tab_marche_pari mp WHERE mp.code = 'OU_2_5' AND ROWNUM = 1),
        0.10, 10000.00, DATE '2026-10-15'
    ) AS obj FROM dual
    UNION ALL
    SELECT LimiteMise_t(
        3,
        (SELECT REF(b) FROM tab_bookmaker b WHERE b.nom = 'Winamax' AND ROWNUM = 1),
        (SELECT REF(mp) FROM tab_marche_pari mp WHERE mp.code = 'SCORE_EXACT' AND ROWNUM = 1),
        0.10, 1000.00, DATE '2026-10-15'
    ) AS obj FROM dual
    UNION ALL
    SELECT LimiteMise_t(
        4,
        (SELECT REF(b) FROM tab_bookmaker b WHERE b.nom = 'Betclic' AND ROWNUM = 1),
        (SELECT REF(mp) FROM tab_marche_pari mp WHERE mp.code = 'BTTS' AND ROWNUM = 1),
        0.20, 5000.00, DATE '2026-10-15'
    ) AS obj FROM dual
    UNION ALL
    SELECT LimiteMise_t(
        5,
        (SELECT REF(b) FROM tab_bookmaker b WHERE b.nom = 'Unibet' AND ROWNUM = 1),
        (SELECT REF(mp) FROM tab_marche_pari mp WHERE mp.code = 'DOUBLE_CHANCE' AND ROWNUM = 1),
        0.05, 20000.00, DATE '2026-10-15'
    ) AS obj FROM dual
) src
WHERE NOT EXISTS (
    SELECT 1
    FROM tab_limite_mise dst
    WHERE dst.limite_id = src.obj.limite_id
);

-- 2. Rattachement de bookmaker_ref et marche_ref si les lignes 1 à 5 existaient déjà avec REF NULL
UPDATE tab_limite_mise lm
SET bookmaker_ref = (
        SELECT REF(b) FROM tab_bookmaker b
        WHERE b.nom = CASE
            WHEN lm.limite_id IN (1, 2, 3) THEN 'Winamax'
            WHEN lm.limite_id = 4 THEN 'Betclic'
            WHEN lm.limite_id = 5 THEN 'Unibet'
        END
          AND ROWNUM = 1
    ),
    marche_ref = (
        SELECT REF(mp) FROM tab_marche_pari mp
        WHERE mp.code = CASE
            WHEN lm.limite_id = 1 THEN '1X2'
            WHEN lm.limite_id = 2 THEN 'OU_2_5'
            WHEN lm.limite_id = 3 THEN 'SCORE_EXACT'
            WHEN lm.limite_id = 4 THEN 'BTTS'
            WHEN lm.limite_id = 5 THEN 'DOUBLE_CHANCE'
        END
          AND ROWNUM = 1
    )
WHERE lm.limite_id BETWEEN 1 AND 5
  AND (lm.bookmaker_ref IS NULL OR lm.marche_ref IS NULL);

COMMIT;

-- Fin du script 50_insert_limite_mise.sql