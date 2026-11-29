-- ============================================================================
-- Réf. : Oracle Corp. (2023) Object-Relational Developer's Guide; Date (2004) Intro. to Database Systems; Booch et al. (2005) UML User Guide.
-- SCRIPT : INSERT — Package 4 : Transfert (Données réelles)
-- Projet : GlobalFoot
-- Sources : transfermarkt.com
-- Dépendance : Requiert tab_joueur, tab_club
-- ============================================================================

SET SERVEROUTPUT ON;

INSERT INTO tab_transfert
SELECT src.obj
FROM (
    -- 1. Transfert de Kylian Mbappé (PSG -> Real Madrid, été 2024)
    SELECT Transfert_t(
        1,
        (SELECT REF(j) FROM tab_joueur j WHERE j.nom = 'Mbappé' AND j.prenom = 'Kylian' AND ROWNUM = 1),
        (SELECT REF(c) FROM tab_club c WHERE c.nom = 'Paris Saint-Germain'),
        (SELECT REF(c) FROM tab_club c WHERE c.nom = 'Real Madrid'),
        DATE '2024-07-01',
        0.00, 5000000.00, 10.0, 'TERMINE', 'ETE'
    ) AS obj FROM dual
    UNION ALL
    -- 2. Transfert de Jude Bellingham (Borussia Dortmund -> Real Madrid, été 2023)
    SELECT Transfert_t(
        2,
        (SELECT REF(j) FROM tab_joueur j WHERE j.nom = 'Bellingham' AND j.prenom = 'Jude' AND ROWNUM = 1),
        (SELECT REF(c) FROM tab_club c WHERE c.nom = 'Borussia Dortmund'),
        (SELECT REF(c) FROM tab_club c WHERE c.nom = 'Real Madrid'),
        DATE '2023-07-01',
        103000000.00, 30000000.00, 10.0, 'TERMINE', 'ETE'
    ) FROM dual
    UNION ALL
    -- 3. Transfert d'Erling Haaland (Borussia Dortmund -> Manchester City, été 2022)
    SELECT Transfert_t(
        3,
        (SELECT REF(j) FROM tab_joueur j WHERE j.nom = 'Haaland' AND j.prenom = 'Erling' AND ROWNUM = 1),
        (SELECT REF(c) FROM tab_club c WHERE c.nom = 'Borussia Dortmund'),
        (SELECT REF(c) FROM tab_club c WHERE c.nom = 'Manchester City'),
        DATE '2022-07-01',
        60000000.00, 10000000.00, 5.0, 'TERMINE', 'ETE'
    ) FROM dual
    UNION ALL
    -- 4. Transfert de Vinícius Júnior (Flamengo -> Real Madrid, été 2018)
    SELECT Transfert_t(
        4,
        (SELECT REF(j) FROM tab_joueur j WHERE (j.nom LIKE '%Vinícius%' OR j.prenom LIKE '%Vinícius%') AND ROWNUM = 1),
        (SELECT REF(c) FROM tab_club c WHERE c.nom = 'Flamengo'),
        (SELECT REF(c) FROM tab_club c WHERE c.nom = 'Real Madrid'),
        DATE '2018-07-12',
        45000000.00, 5000000.00, 10.0, 'TERMINE', 'ETE'
    ) FROM dual
) src
WHERE NOT EXISTS (
    SELECT 1
    FROM tab_transfert dst
    WHERE dst.transfert_id = src.obj.transfert_id
);

COMMIT;

-- Fin du script 27_insert_transfert.sql