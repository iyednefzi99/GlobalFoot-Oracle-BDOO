-- ============================================================================
-- Réf. : Oracle Corp. (2023) Object-Relational Developer's Guide; Date (2004) Intro. to Database Systems; Booch et al. (2005) UML User Guide.
-- SCRIPT : INSERT — Package 4 : Blessure (Données réelles 2026)
-- Projet : GlobalFoot
-- Sources : physioroom.com, sites officiels des clubs
-- Dépendance : Requiert tab_joueur, tab_staff_medical
-- ============================================================================

SET SERVEROUTPUT ON;

INSERT INTO tab_blessure
SELECT src.obj
FROM (
    -- 1. Blessure de Vinícius Júnior (Entorse cheville, octobre 2026)
    SELECT Blessure_t(
        1,
        (SELECT REF(j) FROM tab_joueur j WHERE (j.nom LIKE '%Vinícius%' OR j.prenom LIKE '%Vinícius%') AND ROWNUM = 1),
        'Entorse de la cheville', 'Modérée',
        DATE '2026-10-01', DATE '2026-10-15', 3,
        'Entorse latérale de la cheville gauche', 'Kinésithérapie',
        (SELECT REF(sm) FROM tab_staff_medical sm WHERE ROWNUM = 1)
    ) AS obj FROM dual
    UNION ALL
    -- 2. Blessure de Jude Bellingham (Douleur à l'aine, septembre 2026)
    SELECT Blessure_t(
        2,
        (SELECT REF(j) FROM tab_joueur j WHERE j.nom = 'Bellingham' AND j.prenom = 'Jude' AND ROWNUM = 1),
        'Douleur à l''aine', 'Légère',
        DATE '2026-09-20', DATE '2026-09-30', 1,
        'Élongation musculaire de l''aine', 'Repos, Kinésithérapie',
        (SELECT REF(sm) FROM tab_staff_medical sm WHERE ROWNUM = 1)
    ) FROM dual
    UNION ALL
    -- 3. Blessure d'Erling Haaland (Fracture du métatarse, août 2026)
    SELECT Blessure_t(
        3,
        (SELECT REF(j) FROM tab_joueur j WHERE j.nom = 'Haaland' AND j.prenom = 'Erling' AND ROWNUM = 1),
        'Fracture du métatarse', 'Grave',
        DATE '2026-08-10', DATE '2026-11-10', 9,
        'Fracture du 5ème métatarse du pied droit', 'Chirurgie, Rééducation',
        (SELECT REF(sm) FROM tab_staff_medical sm WHERE ROWNUM = 1)
    ) FROM dual
) src
WHERE NOT EXISTS (
    SELECT 1
    FROM tab_blessure dst
    WHERE dst.blessure_id = src.obj.blessure_id
);

COMMIT;

-- Fin du script 28_insert_blessure.sql