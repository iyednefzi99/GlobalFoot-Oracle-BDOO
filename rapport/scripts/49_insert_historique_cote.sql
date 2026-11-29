-- ============================================================================
-- Réf. : Oracle Corp. (2023) Object-Relational Developer's Guide; Date (2004) Intro. to Database Systems; Booch et al. (2005) UML User Guide.
-- SCRIPT : INSERT — Package 7 : Historique Cote (Données réelles 2026)
-- Projet : GlobalFoot
-- Sources : oddsportal.com
-- Dépendance : Requiert tab_cote_match
-- ============================================================================

SET SERVEROUTPUT ON;

-- 1. Insertion idempotente de l'historique des cotes (1 à 6)
INSERT INTO tab_historique_cote
SELECT src.obj
FROM (
    SELECT HistoriqueCote_t(
        1,
        (SELECT REF(cm) FROM tab_cote_match cm WHERE cm.cote_id = 1 AND ROWNUM = 1),
        1.90, 1.85, TIMESTAMP '2026-10-15 20:30:00',
        'Volume parié important sur victoire domicile'
    ) AS obj FROM dual
    UNION ALL
    SELECT HistoriqueCote_t(
        2,
        (SELECT REF(cm) FROM tab_cote_match cm WHERE cm.cote_id = 2 AND ROWNUM = 1),
        3.50, 3.40, TIMESTAMP '2026-10-15 20:35:00',
        'Blessure d''un joueur clé annoncée'
    ) AS obj FROM dual
    UNION ALL
    SELECT HistoriqueCote_t(
        3,
        (SELECT REF(cm) FROM tab_cote_match cm WHERE cm.cote_id = 3 AND ROWNUM = 1),
        4.00, 4.20, TIMESTAMP '2026-10-15 20:40:00',
        'Volume parié important sur victoire extérieur'
    ) AS obj FROM dual
    UNION ALL
    SELECT HistoriqueCote_t(
        4,
        (SELECT REF(cm) FROM tab_cote_match cm WHERE cm.cote_id = 4 AND ROWNUM = 1),
        1.70, 1.65, TIMESTAMP '2026-10-29 20:30:00',
        'Confirmation du onze titulaire'
    ) AS obj FROM dual
    UNION ALL
    SELECT HistoriqueCote_t(
        5,
        (SELECT REF(cm) FROM tab_cote_match cm WHERE cm.cote_id = 5 AND ROWNUM = 1),
        4.10, 4.00, TIMESTAMP '2026-10-29 20:35:00',
        'Météo défensive attendue'
    ) AS obj FROM dual
    UNION ALL
    SELECT HistoriqueCote_t(
        6,
        (SELECT REF(cm) FROM tab_cote_match cm WHERE cm.cote_id = 6 AND ROWNUM = 1),
        4.80, 5.00, TIMESTAMP '2026-10-29 20:40:00',
        'Blessure de l''attaquant star'
    ) AS obj FROM dual
) src
WHERE NOT EXISTS (
    SELECT 1
    FROM tab_historique_cote dst
    WHERE dst.historique_id = src.obj.historique_id
);

-- 2. Rattachement de cote_ref si les lignes 1 à 6 existaient déjà avec REF NULL
UPDATE tab_historique_cote hc
SET cote_ref = (
        SELECT REF(cm)
        FROM tab_cote_match cm
        WHERE cm.cote_id = hc.historique_id
          AND ROWNUM = 1
    )
WHERE hc.historique_id BETWEEN 1 AND 6
  AND hc.cote_ref IS NULL;

COMMIT;

-- Fin du script 49_insert_historique_cote.sql