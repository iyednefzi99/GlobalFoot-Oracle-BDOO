-- ============================================================================
-- Réf. : Oracle Corp. (2023) Object-Relational Developer's Guide; Date (2004) Intro. to Database Systems; Booch et al. (2005) UML User Guide.
-- SCRIPT : INSERT — Package 6 : Arbitre Vidéo (Données réelles 2026)
-- Projet : GlobalFoot
-- Sources : fifa.com, worldreferee.com
-- Dépendance : Requiert tab_arbitre
-- ============================================================================

SET SERVEROUTPUT ON;

-- 1. Insertion idempotente des arbitres vidéo (1 à 4)
INSERT INTO tab_arbitre_video
SELECT src.obj
FROM (
    SELECT ArbitreVideo_t(
        1,
        (SELECT REF(a) FROM tab_arbitre a
         WHERE UPPER(a.nom) LIKE '%TURPIN%'
           AND (UPPER(a.prenom) LIKE '%CLEMENT%' OR UPPER(a.prenom) LIKE '%CLÉMENT%')
           AND ROWNUM = 1),
        DATE '2023-01-15', 15, 5, 'Club A'
    ) AS obj FROM dual
    UNION ALL
    SELECT ArbitreVideo_t(
        2,
        (SELECT REF(a) FROM tab_arbitre a
         WHERE (UPPER(a.nom) LIKE '%MUNIZ%' OR UPPER(a.nom) LIKE '%MUÑIZ%')
           AND UPPER(a.prenom) LIKE '%ALEJANDRO%'
           AND ROWNUM = 1),
        DATE '2022-06-01', 10, 3, 'Club B'
    ) AS obj FROM dual
    UNION ALL
    SELECT ArbitreVideo_t(
        3,
        (SELECT REF(a) FROM tab_arbitre a
         WHERE UPPER(a.nom) LIKE '%OLIVER%'
           AND UPPER(a.prenom) LIKE '%MICHAEL%'
           AND ROWNUM = 1),
        DATE '2021-03-15', 20, 8, 'Club C'
    ) AS obj FROM dual
    UNION ALL
    SELECT ArbitreVideo_t(
        4,
        (SELECT REF(a) FROM tab_arbitre a
         WHERE UPPER(a.nom) LIKE '%ORSATO%'
           AND UPPER(a.prenom) LIKE '%DANIELE%'
           AND ROWNUM = 1),
        DATE '2020-09-10', 25, 12, 'Club D'
    ) AS obj FROM dual
) src
WHERE NOT EXISTS (
    SELECT 1
    FROM tab_arbitre_video dst
    WHERE dst.arbitre_video_id = src.obj.arbitre_video_id
);

-- 2. Rattachement de arbitre_ref si les lignes 1 à 4 existaient déjà avec REF NULL
UPDATE tab_arbitre_video av
SET arbitre_ref = (
        SELECT REF(a)
        FROM tab_arbitre a
        WHERE ROWNUM = 1
          AND (
              (av.arbitre_video_id = 1 AND UPPER(a.nom) LIKE '%TURPIN%') OR
              (av.arbitre_video_id = 2 AND (UPPER(a.nom) LIKE '%MUNIZ%' OR UPPER(a.nom) LIKE '%MUÑIZ%')) OR
              (av.arbitre_video_id = 3 AND UPPER(a.nom) LIKE '%OLIVER%') OR
              (av.arbitre_video_id = 4 AND UPPER(a.nom) LIKE '%ORSATO%')
          )
    )
WHERE av.arbitre_video_id BETWEEN 1 AND 4
  AND av.arbitre_ref IS NULL;

COMMIT;

-- Fin du script 41_insert_arbitre_video.sql