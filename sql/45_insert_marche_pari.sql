-- ============================================================================
-- Réf. : Oracle Corp. (2023) Object-Relational Developer's Guide; Date (2004) Intro. to Database Systems; Booch et al. (2005) UML User Guide.
-- SCRIPT : INSERT — Package 7 : Marché Pari (Données réelles)
-- Projet : GlobalFoot
-- Sources : winamax.fr, betclic.fr
-- ============================================================================

SET SERVEROUTPUT ON;

INSERT INTO tab_marche_pari
SELECT src.obj
FROM (
    SELECT MarchePari_t(
        1, '1X2', 'Résultat match 1X2', 'Victoire domicile / Nul / Victoire extérieur',
        'Résultat', 0, 1.01, 50.00, 'Résultat après 90 min', 'Match annulé',
        10000.00, 1, TIMESTAMP '2026-10-15 20:00:00'
    ) AS obj FROM dual
    UNION ALL
    SELECT MarchePari_t(
        2, 'OU_2_5', 'Over/Under 2.5 buts', 'Plus ou moins de 2.5 buts', 'Buts',
        0, 1.01, 20.00, 'Buts après 90 min', 'Match annulé', 5000.00, 1,
        TIMESTAMP '2026-10-15 20:00:00'
    ) AS obj FROM dual
    UNION ALL
    SELECT MarchePari_t(
        3, 'BTTS', 'Les deux équipes marquent', 'Oui / Non', 'Buts', 0, 1.01,
        10.00, 'Les deux équipes marquent après 90 min', 'Match annulé',
        5000.00, 1, TIMESTAMP '2026-10-15 20:00:00'
    ) AS obj FROM dual
    UNION ALL
    SELECT MarchePari_t(
        4, 'SCORE_EXACT', 'Score exact', 'Score final exact du match', 'Score',
        0, 1.01, 100.00, 'Score après 90 min', 'Match annulé', 1000.00, 0,
        TIMESTAMP '2026-10-15 20:00:00'
    ) AS obj FROM dual
    UNION ALL
    SELECT MarchePari_t(
        5, 'DOUBLE_CHANCE', 'Double chance', '1X / X2 / 12', 'Résultat',
        0, 1.01, 10.00, 'Double chance après 90 min', 'Match annulé',
        5000.00, 1, TIMESTAMP '2026-10-15 20:00:00'
    ) AS obj FROM dual
    UNION ALL
    SELECT MarchePari_t(
        6, 'MI_TEMPS_FIN', 'Mi-temps / Fin de match', 'Résultat MT / Résultat FM',
        'Mi-temps', 0, 1.01, 50.00, 'Résultat MT et FM', 'Match annulé',
        3000.00, 0, TIMESTAMP '2026-10-15 20:00:00'
    ) AS obj FROM dual
) src
WHERE NOT EXISTS (
    SELECT 1
    FROM tab_marche_pari dst
    WHERE dst.marche_id = src.obj.marche_id
       OR dst.code = src.obj.code
);

COMMIT;

-- Fin du script 45_insert_marche_pari.sql
SELECT marche_id, code, libelle, categorie, min_odd, max_odd, is_popular
FROM tab_marche_pari
ORDER BY marche_id;