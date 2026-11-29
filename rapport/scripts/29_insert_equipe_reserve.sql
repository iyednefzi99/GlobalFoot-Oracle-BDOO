-- ============================================================================
-- Réf. : Oracle Corp. (2023) Object-Relational Developer's Guide; Date (2004) Intro. to Database Systems; Booch et al. (2005) UML User Guide.
-- SCRIPT : INSERT — Package 4 : Équipe Réserve (Données réelles)
-- Projet : GlobalFoot
-- Sources : realmadrid.com, fcbarcelona.com
-- Dépendance : Requiert tab_club, tab_entraineur, tab_competition
-- ============================================================================

SET SERVEROUTPUT ON;

INSERT INTO tab_equipe_reserve
SELECT src.obj
FROM (
    -- 1. Real Madrid Castilla (U19)
    SELECT EquipeReserve_t(
        1,
        (SELECT REF(c) FROM tab_club c WHERE c.nom = 'Real Madrid'),
        'U19',
        NULL,
        NULL,
        'Ciudad Real Madrid (Valdebebas)',
        5
    ) AS obj FROM dual
    UNION ALL
    -- 2. FC Barcelona Atlètic (U23)
    SELECT EquipeReserve_t(
        2,
        (SELECT REF(c) FROM tab_club c WHERE c.nom = 'FC Barcelone'),
        'U23',
        NULL,
        NULL,
        'Ciutat Esportiva Joan Gamper (Barcelone)',
        4
    ) FROM dual
    UNION ALL
    -- 3. PSG Reserve (RESERVE)
    SELECT EquipeReserve_t(
        3,
        (SELECT REF(c) FROM tab_club c WHERE c.nom = 'Paris Saint-Germain'),
        'RESERVE',
        NULL,
        NULL,
        'Campus PSG (Poissy)',
        3
    ) FROM dual
) src
WHERE NOT EXISTS (
    SELECT 1
    FROM tab_equipe_reserve dst
    WHERE dst.equipe_reserve_id = src.obj.equipe_reserve_id
);

COMMIT;

-- Fin du script 29_insert_equipe_reserve.sql