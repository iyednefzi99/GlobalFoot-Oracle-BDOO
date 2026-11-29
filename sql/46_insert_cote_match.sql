-- ============================================================================
-- Réf. : Oracle Corp. (2023) Object-Relational Developer's Guide; Date (2004) Intro. to Database Systems; Booch et al. (2005) UML User Guide.
-- SCRIPT : INSERT — Package 7 : Cote Match (Données réelles 2026)
-- Projet : GlobalFoot
-- Sources : oddsportal.com, winamax.fr
-- Dépendance : Requiert tab_match, tab_bookmaker, tab_marche_pari
-- ============================================================================

SET SERVEROUTPUT ON;

-- 1. Insertion idempotente des cotes de match (1 à 9)
INSERT INTO tab_cote_match
SELECT src.obj
FROM (
    -- Match 1: Real Madrid vs PSG - Cotes Winamax
    SELECT CoteMatch_t(
        1,
        (SELECT REF(m) FROM tab_match m WHERE m.match_id = 1 AND ROWNUM = 1),
        (SELECT REF(b) FROM tab_bookmaker b WHERE b.nom = 'Winamax' AND ROWNUM = 1),
        (SELECT REF(mp) FROM tab_marche_pari mp WHERE mp.code = '1X2' AND ROWNUM = 1),
        'Victoire domicile', 1.85,
        TIMESTAMP '2026-10-15 20:30:00', '1X2', 1.90, 1.85, 1.80,
        50000, 10000, 30000, 0.54, 1.85, 0.05,
        1, 5000
    ) AS obj FROM dual
    UNION ALL
    SELECT CoteMatch_t(
        2,
        (SELECT REF(m) FROM tab_match m WHERE m.match_id = 1 AND ROWNUM = 1),
        (SELECT REF(b) FROM tab_bookmaker b WHERE b.nom = 'Winamax' AND ROWNUM = 1),
        (SELECT REF(mp) FROM tab_marche_pari mp WHERE mp.code = '1X2' AND ROWNUM = 1),
        'Nul', 3.40,
        TIMESTAMP '2026-10-15 20:30:00', '1X2', 3.50, 3.40, 3.30,
        20000, 40000, 15000, 0.29, 3.40, 0.05,
        1, 5000
    ) AS obj FROM dual
    UNION ALL
    SELECT CoteMatch_t(
        3,
        (SELECT REF(m) FROM tab_match m WHERE m.match_id = 1 AND ROWNUM = 1),
        (SELECT REF(b) FROM tab_bookmaker b WHERE b.nom = 'Winamax' AND ROWNUM = 1),
        (SELECT REF(mp) FROM tab_marche_pari mp WHERE mp.code = '1X2' AND ROWNUM = 1),
        'Victoire extérieur', 4.20,
        TIMESTAMP '2026-10-15 20:30:00', '1X2', 4.00, 4.20, 4.50,
        10000, 20000, 55000, 0.23, 4.20, 0.05,
        1, 5000
    ) AS obj FROM dual
    -- Match 1: Real Madrid vs PSG - Cotes Betclic
    UNION ALL
    SELECT CoteMatch_t(
        4,
        (SELECT REF(m) FROM tab_match m WHERE m.match_id = 1 AND ROWNUM = 1),
        (SELECT REF(b) FROM tab_bookmaker b WHERE b.nom = 'Betclic' AND ROWNUM = 1),
        (SELECT REF(mp) FROM tab_marche_pari mp WHERE mp.code = '1X2' AND ROWNUM = 1),
        'Victoire domicile', 1.80,
        TIMESTAMP '2026-10-15 20:30:00', '1X2', 1.85, 1.80, 1.75,
        45000, 12000, 28000, 0.56, 1.80, 0.05,
        1, 5000
    ) AS obj FROM dual
    UNION ALL
    SELECT CoteMatch_t(
        5,
        (SELECT REF(m) FROM tab_match m WHERE m.match_id = 1 AND ROWNUM = 1),
        (SELECT REF(b) FROM tab_bookmaker b WHERE b.nom = 'Betclic' AND ROWNUM = 1),
        (SELECT REF(mp) FROM tab_marche_pari mp WHERE mp.code = '1X2' AND ROWNUM = 1),
        'Nul', 3.50,
        TIMESTAMP '2026-10-15 20:30:00', '1X2', 3.60, 3.50, 3.40,
        18000, 42000, 14000, 0.28, 3.50, 0.05,
        1, 5000
    ) AS obj FROM dual
    UNION ALL
    SELECT CoteMatch_t(
        6,
        (SELECT REF(m) FROM tab_match m WHERE m.match_id = 1 AND ROWNUM = 1),
        (SELECT REF(b) FROM tab_bookmaker b WHERE b.nom = 'Betclic' AND ROWNUM = 1),
        (SELECT REF(mp) FROM tab_marche_pari mp WHERE mp.code = '1X2' AND ROWNUM = 1),
        'Victoire extérieur', 4.50,
        TIMESTAMP '2026-10-15 20:30:00', '1X2', 4.30, 4.50, 4.80,
        9000, 22000, 58000, 0.22, 4.50, 0.05,
        1, 5000
    ) AS obj FROM dual
    -- Match 3: Manchester City vs Liverpool - Cotes Winamax
    UNION ALL
    SELECT CoteMatch_t(
        7,
        (SELECT REF(m) FROM tab_match m WHERE m.match_id = 3 AND ROWNUM = 1),
        (SELECT REF(b) FROM tab_bookmaker b WHERE b.nom = 'Winamax' AND ROWNUM = 1),
        (SELECT REF(mp) FROM tab_marche_pari mp WHERE mp.code = '1X2' AND ROWNUM = 1),
        'Victoire domicile', 1.65,
        TIMESTAMP '2026-10-29 20:30:00', '1X2', 1.70, 1.65, 1.60,
        60000, 8000, 20000, 0.61, 1.65, 0.05,
        1, 5000
    ) AS obj FROM dual
    UNION ALL
    SELECT CoteMatch_t(
        8,
        (SELECT REF(m) FROM tab_match m WHERE m.match_id = 3 AND ROWNUM = 1),
        (SELECT REF(b) FROM tab_bookmaker b WHERE b.nom = 'Winamax' AND ROWNUM = 1),
        (SELECT REF(mp) FROM tab_marche_pari mp WHERE mp.code = '1X2' AND ROWNUM = 1),
        'Nul', 4.00,
        TIMESTAMP '2026-10-29 20:30:00', '1X2', 4.10, 4.00, 3.90,
        15000, 45000, 12000, 0.25, 4.00, 0.05,
        1, 5000
    ) AS obj FROM dual
    UNION ALL
    SELECT CoteMatch_t(
        9,
        (SELECT REF(m) FROM tab_match m WHERE m.match_id = 3 AND ROWNUM = 1),
        (SELECT REF(b) FROM tab_bookmaker b WHERE b.nom = 'Winamax' AND ROWNUM = 1),
        (SELECT REF(mp) FROM tab_marche_pari mp WHERE mp.code = '1X2' AND ROWNUM = 1),
        'Victoire extérieur', 5.00,
        TIMESTAMP '2026-10-29 20:30:00', '1X2', 4.80, 5.00, 5.50,
        8000, 18000, 62000, 0.20, 5.00, 0.05,
        1, 5000
    ) AS obj FROM dual
) src
WHERE NOT EXISTS (
    SELECT 1
    FROM tab_cote_match dst
    WHERE dst.cote_id = src.obj.cote_id
);

-- 2. Rattachement des REF si les lignes 1 à 9 existaient déjà avec REF NULL
UPDATE tab_cote_match cm
SET match_ref = (
        SELECT REF(m) FROM tab_match m
        WHERE m.match_id = CASE WHEN cm.cote_id <= 6 THEN 1 ELSE 3 END
          AND ROWNUM = 1
    ),
    bookmaker_ref = (
        SELECT REF(b) FROM tab_bookmaker b
        WHERE b.nom = CASE WHEN cm.cote_id BETWEEN 4 AND 6 THEN 'Betclic' ELSE 'Winamax' END
          AND ROWNUM = 1
    ),
    marche_ref = (
        SELECT REF(mp) FROM tab_marche_pari mp
        WHERE mp.code = '1X2'
          AND ROWNUM = 1
    )
WHERE cm.cote_id BETWEEN 1 AND 9
  AND (cm.match_ref IS NULL OR cm.bookmaker_ref IS NULL OR cm.marche_ref IS NULL);

COMMIT;

-- Fin du script 46_insert_cote_match.sql