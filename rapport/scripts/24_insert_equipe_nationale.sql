-- ============================================================================
-- Réf. : Oracle Corp. (2023) Object-Relational Developer's Guide; Date (2004) Intro. to Database Systems; Booch et al. (2005) UML User Guide.
-- SCRIPT : INSERT / MERGE — Package 4 : Équipe Nationale (Données réelles 2026)
-- Projet : GlobalFoot
-- Sources : fifa.com (World Ranking)
-- Dépendance : tab_association_nationale, tab_confederation, tab_entraineur, tab_stade
-- ============================================================================
-- Sources données : https://afa.com.ar, https://afa.com.ar/logo.png, https://cbf.com.br, https://cbf.com.br/logo.png, https://dfb.de, https://dfb.de/logo.png, https://fff.fr, https://fff.fr/logo.png, https://rfef.es, https://rfef.es/logo.png

SET SERVEROUTPUT ON;

MERGE INTO tab_equipe_nationale dst
USING (
    -- 1. Équipe de France (Classement FIFA #2)
    SELECT EquipeNationale_t(
        101, 'Équipe de France', 'FRA',
        (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'FRA'),
        1904, 'Bleu, Blanc, Rouge', 'Les Bleus', 'https://fff.fr', 50000000,
        'Philippe Diallo', NULL, 2, 'https://fff.fr/logo.png', 1,
        'FRA', 2,
        (SELECT REF(c) FROM tab_confederation c WHERE c.code_abbr = 'UEFA'),
        (SELECT REF(e) FROM tab_entraineur e WHERE e.nom = 'Deschamps'),
        2, 2, 16, 11,
        (SELECT REF(s) FROM tab_stade s WHERE s.nom = 'Stade de France'),
        'Centre Technique National de Clairefontaine',
        'Philippe Diallo', 'https://fff.fr', 'La Marseillaise',
        'Nike', 26, DATE '2026-10-01'
    ) AS obj FROM dual
    UNION ALL
    -- 2. Équipe du Brésil (Classement FIFA #1)
    SELECT EquipeNationale_t(
        102, 'Équipe du Brésil', 'BRA',
        (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'BRA'),
        1914, 'Jaune et Vert', 'Seleção', 'https://cbf.com.br', 200000000,
        'Ednaldo Rodrigues', NULL, 1, 'https://cbf.com.br/logo.png', 1,
        'BRA', 1,
        (SELECT REF(c) FROM tab_confederation c WHERE c.code_abbr = 'CONMEBOL'),
        NULL,
        5, 9, 22, 38,
        (SELECT REF(s) FROM tab_stade s WHERE s.nom = 'Maracanã'),
        'Granja Comary (Teresópolis)',
        'Ednaldo Rodrigues', 'https://cbf.com.br', 'Hino Nacional Brasileiro',
        'Nike', 26, DATE '2026-10-01'
    ) FROM dual
    UNION ALL
    -- 3. Équipe d'Argentine (Championne du monde)
    SELECT EquipeNationale_t(
        103, 'Équipe d''Argentine', 'ARG',
        (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'ARG'),
        1893, 'Bleu ciel et Blanc', 'La Albiceleste', 'https://afa.com.ar', 100000000,
        'Claudio Tapia', NULL, 1, 'https://afa.com.ar/logo.png', 1,
        'ARG', 1,
        (SELECT REF(c) FROM tab_confederation c WHERE c.code_abbr = 'CONMEBOL'),
        NULL,
        3, 16, 18, 44,
        NULL,
        'Predio Lionel Andrés Messi (Ezeiza)',
        'Claudio Tapia', 'https://afa.com.ar', 'Himno Nacional Argentino',
        'Adidas', 26, DATE '2026-10-01'
    ) FROM dual
    UNION ALL
    -- 4. Équipe d'Allemagne (Classement FIFA #11)
    SELECT EquipeNationale_t(
        104, 'Équipe d''Allemagne', 'GER',
        (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'GER'),
        1900, 'Blanc et Noir', 'Die Mannschaft', 'https://dfb.de', 250000000,
        'Bernd Neuendorf', NULL, 11, 'https://dfb.de/logo.png', 1,
        'GER', 11,
        (SELECT REF(c) FROM tab_confederation c WHERE c.code_abbr = 'UEFA'),
        NULL,
        4, 3, 20, 14,
        NULL,
        'DFB-Campus (Francfort)',
        'Bernd Neuendorf', 'https://dfb.de', 'Deutschlandlied',
        'Adidas', 26, DATE '2026-10-01'
    ) FROM dual
    UNION ALL
    -- 5. Équipe d'Espagne (Championne d'Europe 2024)
    SELECT EquipeNationale_t(
        105, 'Équipe d''Espagne', 'ESP',
        (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'ESP'),
        1909, 'Rouge et Jaune', 'La Roja', 'https://rfef.es', 150000000,
        'Rafael Louzán', NULL, 3, 'https://rfef.es/logo.png', 1,
        'ESP', 3,
        (SELECT REF(c) FROM tab_confederation c WHERE c.code_abbr = 'UEFA'),
        NULL,
        1, 4, 16, 12,
        NULL,
        'Ciudad del Fútbol de Las Rozas',
        'Rafael Louzán', 'https://rfef.es', 'Marcha Real',
        'Adidas', 26, DATE '2026-10-01'
    ) FROM dual
) src
ON (dst.equipe_id = src.obj.equipe_id)
WHEN MATCHED THEN
    UPDATE SET
        dst.nom                         = src.obj.nom,
        dst.nom_court                   = src.obj.nom_court,
        dst.pays_ref                    = src.obj.pays_ref,
        dst.annee_fondation             = src.obj.annee_fondation,
        dst.couleurs                    = src.obj.couleurs,
        dst.surnom                      = src.obj.surnom,
        dst.site_web                    = src.obj.site_web,
        dst.budget                      = src.obj.budget,
        dst.presidente                  = src.obj.presidente,
        dst.classement                  = src.obj.classement,
        dst.logo_url                    = src.obj.logo_url,
        dst.est_professionnel           = src.obj.est_professionnel,
        dst.code_fifa                   = src.obj.code_fifa,
        dst.classement_fifa             = src.obj.classement_fifa,
        dst.confederation_ref           = src.obj.confederation_ref,
        dst.entraineur_ref              = src.obj.entraineur_ref,
        dst.titres_coupe_monde          = src.obj.titres_coupe_monde,
        dst.titres_continentaux         = src.obj.titres_continentaux,
        dst.participations_cdm          = src.obj.participations_cdm,
        dst.participations_continentales= src.obj.participations_continentales,
        dst.stade_domicile_ref          = src.obj.stade_domicile_ref,
        dst.centre_entrainement         = src.obj.centre_entrainement,
        dst.president_federation        = src.obj.president_federation,
        dst.site_federation             = src.obj.site_federation,
        dst.hymne_national              = src.obj.hymne_national,
        dst.equipementier               = src.obj.equipementier,
        dst.effectif_joueurs            = src.obj.effectif_joueurs,
        dst.derniere_maj_classement_fifa= src.obj.derniere_maj_classement_fifa
WHEN NOT MATCHED THEN
    INSERT VALUES (src.obj);

COMMIT;

-- Fin du script 24_insert_equipe_nationale.sql