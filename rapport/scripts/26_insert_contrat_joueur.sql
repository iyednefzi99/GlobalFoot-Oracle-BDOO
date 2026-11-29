-- ============================================================================
-- Réf. : Oracle Corp. (2023) Object-Relational Developer's Guide; Date (2004) Intro. to Database Systems; Booch et al. (2005) UML User Guide.
-- SCRIPT : INSERT / MERGE — Package 4 : Contrat Joueur (Données réelles 2026)
-- Projet : GlobalFoot
-- Sources : transfermarkt.com
-- Dépendance : Requiert tab_joueur, tab_club
-- ============================================================================

SET SERVEROUTPUT ON;

MERGE INTO tab_contrat_joueur dst
USING (
    -- 1. Contrat de Kylian Mbappé (Real Madrid)
    SELECT ContratJoueur_t(
        1,
        (SELECT REF(j) FROM tab_joueur j WHERE j.nom = 'Mbappé' AND j.prenom = 'Kylian' AND ROWNUM = 1),
        (SELECT REF(c) FROM tab_club c WHERE c.nom = 'Real Madrid'),
        DATE '2024-07-01', DATE '2027-06-30',
        12000000.00, 500000.00, 200000000.00, 1, 1, 1
    ) AS obj FROM dual
    UNION ALL
    -- 2. Contrat de Vinícius Júnior (Real Madrid)
    SELECT ContratJoueur_t(
        2,
        (SELECT REF(j) FROM tab_joueur j WHERE (j.nom LIKE '%Vinícius%' OR j.prenom LIKE '%Vinícius%') AND ROWNUM = 1),
        (SELECT REF(c) FROM tab_club c WHERE c.nom = 'Real Madrid'),
        DATE '2024-07-01', DATE '2027-06-30',
        8000000.00, 300000.00, 150000000.00, 1, 1, 1
    ) FROM dual
    UNION ALL
    -- 3. Contrat de Jude Bellingham (Real Madrid)
    SELECT ContratJoueur_t(
        3,
        (SELECT REF(j) FROM tab_joueur j WHERE j.nom = 'Bellingham' AND j.prenom = 'Jude' AND ROWNUM = 1),
        (SELECT REF(c) FROM tab_club c WHERE c.nom = 'Real Madrid'),
        DATE '2023-07-01', DATE '2029-06-30',
        15000000.00, 1000000.00, 180000000.00, 1, 1, 1
    ) FROM dual
    UNION ALL
    -- 4. Contrat d'Erling Haaland (Manchester City)
    SELECT ContratJoueur_t(
        4,
        (SELECT REF(j) FROM tab_joueur j WHERE j.nom = 'Haaland' AND j.prenom = 'Erling' AND ROWNUM = 1),
        (SELECT REF(c) FROM tab_club c WHERE c.nom = 'Manchester City'),
        DATE '2022-07-01', DATE '2027-06-30',
        20000000.00, 2000000.00, 200000000.00, 1, 1, 1
    ) FROM dual
) src
ON (dst.contrat_id = src.obj.contrat_id)
WHEN MATCHED THEN
    UPDATE SET
        dst.joueur_ref             = src.obj.joueur_ref,
        dst.club_ref               = src.obj.club_ref,
        dst.date_debut             = src.obj.date_debut,
        dst.date_fin               = src.obj.date_fin,
        dst.salaire_annuel_brut    = src.obj.salaire_annuel_brut,
        dst.prime_signature        = src.obj.prime_signature,
        dst.clause_liberatoire     = src.obj.clause_liberatoire,
        dst.clause_non_concurrence = src.obj.clause_non_concurrence,
        dst.option_renouvellement  = src.obj.option_renouvellement,
        dst.est_actif              = src.obj.est_actif
WHEN NOT MATCHED THEN
    INSERT VALUES (src.obj);

COMMIT;

-- Fin du script 26_insert_contrat_joueur.sql