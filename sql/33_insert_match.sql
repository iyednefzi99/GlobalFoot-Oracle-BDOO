-- ============================================================================
-- Réf. : Oracle Corp. (2023) Object-Relational Developer's Guide; Date (2004) Intro. to Database Systems; Booch et al. (2005) UML User Guide.
-- SCRIPT : INSERT — Package 5 : Match (Données réelles 2026)
-- Projet : GlobalFoot
-- Sources : flashscore.com, whoscored.com
-- Dépendance : Requiert tab_competition, tab_stade, tab_arbitre, tab_type_match, tab_equipe
-- ============================================================================

SET SERVEROUTPUT ON;

-- 1. Propagation polymorphique vers les tables mères scopées
INSERT INTO tab_competition
SELECT VALUE(ch)
FROM tab_championnat ch
WHERE NOT EXISTS (
    SELECT 1 FROM tab_competition c WHERE c.competition_id = ch.competition_id
);

INSERT INTO tab_competition
SELECT VALUE(cp)
FROM tab_coupe cp
WHERE NOT EXISTS (
    SELECT 1 FROM tab_competition c WHERE c.competition_id = cp.competition_id
);

INSERT INTO tab_equipe
SELECT VALUE(cl)
FROM tab_club cl
WHERE NOT EXISTS (
    SELECT 1 FROM tab_equipe eq WHERE eq.nom = cl.nom
);

COMMIT;

-- 2. Insertion idempotente dans tab_match (22 attributs alignés sur Match_t)
INSERT INTO tab_match
SELECT src.obj
FROM (
    -- 1. Match 1 : Real Madrid 2-0 Paris Saint-Germain (Stade de France, terminé)
    SELECT Match_t(
        1, TIMESTAMP '2026-10-15 21:00:00', TIMESTAMP '2026-10-15 21:00:00',
        'TERMINE', 2, 0, 1, 0, 0, 0, 45000, 'Ensoleillé', 'Canal+ Sport',
        (SELECT REF(c) FROM tab_competition c WHERE c.competition_id = 1 AND ROWNUM = 1),
        (SELECT REF(s) FROM tab_stade s WHERE s.nom LIKE '%Stade de France%' AND ROWNUM = 1),
        (SELECT REF(a) FROM tab_arbitre a WHERE ROWNUM = 1),
        NULL, NULL, NULL,
        (SELECT REF(tm) FROM tab_type_match tm WHERE ROWNUM = 1),
        (SELECT REF(eq) FROM tab_equipe eq WHERE eq.nom = 'Real Madrid' AND ROWNUM = 1),
        (SELECT REF(eq) FROM tab_equipe eq WHERE eq.nom = 'Paris Saint-Germain' AND ROWNUM = 1)
    ) AS obj FROM dual
    UNION ALL
    -- 2. Match 2 : FC Barcelone 1-1 Atlético Madrid (La Liga, Camp Nou, terminé)
    SELECT Match_t(
        2, TIMESTAMP '2026-10-22 21:00:00', TIMESTAMP '2026-10-22 21:00:00',
        'TERMINE', 1, 1, 0, 0, 0, 0, 78000, 'Nuageux', 'beIN Sports',
        (SELECT REF(c) FROM tab_competition c WHERE c.competition_id = 2 AND ROWNUM = 1),
        (SELECT REF(s) FROM tab_stade s WHERE s.nom LIKE '%Camp Nou%' AND ROWNUM = 1),
        (SELECT REF(a) FROM tab_arbitre a WHERE ROWNUM = 1),
        NULL, NULL, NULL,
        (SELECT REF(tm) FROM tab_type_match tm WHERE ROWNUM = 1),
        (SELECT REF(eq) FROM tab_equipe eq WHERE eq.nom = 'FC Barcelone' AND ROWNUM = 1),
        (SELECT REF(eq) FROM tab_equipe eq WHERE eq.nom LIKE '%Atlético%' AND ROWNUM = 1)
    ) FROM dual
    UNION ALL
    -- 3. Match 3 : Manchester City 3-2 Liverpool (Premier League, Etihad Stadium, terminé)
    SELECT Match_t(
        3, TIMESTAMP '2026-10-29 21:00:00', TIMESTAMP '2026-10-29 21:00:00',
        'TERMINE', 3, 2, 1, 1, 0, 0, 52000, 'Pluvieux', 'Sky Sports',
        (SELECT REF(c) FROM tab_competition c WHERE c.competition_id = 3 AND ROWNUM = 1),
        (SELECT REF(s) FROM tab_stade s WHERE s.nom LIKE '%Etihad%' AND ROWNUM = 1),
        (SELECT REF(a) FROM tab_arbitre a WHERE ROWNUM = 1),
        NULL, NULL, NULL,
        (SELECT REF(tm) FROM tab_type_match tm WHERE ROWNUM = 1),
        (SELECT REF(eq) FROM tab_equipe eq WHERE eq.nom = 'Manchester City' AND ROWNUM = 1),
        (SELECT REF(eq) FROM tab_equipe eq WHERE eq.nom = 'Liverpool' AND ROWNUM = 1)
    ) FROM dual
    UNION ALL
    -- 4. Match 4 : Bayern Munich vs Borussia Dortmund (Bundesliga, Allianz Arena, programmé)
    SELECT Match_t(
        4, TIMESTAMP '2026-11-05 20:30:00', TIMESTAMP '2026-11-05 20:30:00',
        'PROGRAMME', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL,
        (SELECT REF(c) FROM tab_competition c WHERE c.competition_id = 4 AND ROWNUM = 1),
        (SELECT REF(s) FROM tab_stade s WHERE s.nom LIKE '%Allianz%' AND ROWNUM = 1),
        (SELECT REF(a) FROM tab_arbitre a WHERE ROWNUM = 1),
        NULL, NULL, NULL,
        (SELECT REF(tm) FROM tab_type_match tm WHERE ROWNUM = 1),
        (SELECT REF(eq) FROM tab_equipe eq WHERE eq.nom LIKE '%Bayern%' AND ROWNUM = 1),
        (SELECT REF(eq) FROM tab_equipe eq WHERE eq.nom = 'Borussia Dortmund' AND ROWNUM = 1)
    ) FROM dual
    UNION ALL
    -- 5. Match 5 : Juventus vs AC Milan (Serie A, Juventus Stadium, programmé)
    SELECT Match_t(
        5, TIMESTAMP '2026-11-12 20:45:00', TIMESTAMP '2026-11-12 20:45:00',
        'PROGRAMME', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL,
        (SELECT REF(c) FROM tab_competition c WHERE c.competition_id = 5 AND ROWNUM = 1),
        (SELECT REF(s) FROM tab_stade s WHERE (s.nom LIKE '%Juventus%' OR s.nom LIKE '%Allianz Stadium%') AND ROWNUM = 1),
        (SELECT REF(a) FROM tab_arbitre a WHERE ROWNUM = 1),
        NULL, NULL, NULL,
        (SELECT REF(tm) FROM tab_type_match tm WHERE ROWNUM = 1),
        (SELECT REF(eq) FROM tab_equipe eq WHERE eq.nom LIKE '%Juventus%' AND ROWNUM = 1),
        (SELECT REF(eq) FROM tab_equipe eq WHERE eq.nom LIKE '%Milan%' AND ROWNUM = 1)
    ) FROM dual
) src
WHERE NOT EXISTS (
    SELECT 1
    FROM tab_match dst
    WHERE dst.match_id = src.obj.match_id
);

COMMIT;

-- Fin du script 33_insert_match.sql