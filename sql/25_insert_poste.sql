-- ============================================================================
-- Réf. : Oracle Corp. (2023) Object-Relational Developer's Guide; Date (2004) Intro. to Database Systems; Booch et al. (2005) UML User Guide.
-- SCRIPT : INSERT / MERGE — Package 4 : Poste (Données réelles football)
-- Projet : GlobalFoot
-- ============================================================================

SET SERVEROUTPUT ON;

MERGE INTO tab_poste dst
USING (
    SELECT Poste_t(1, 'GK',  'Gardien de but',    'Surface de but',     1,  'Gardien',           1, 5)  AS obj FROM dual UNION ALL
    SELECT Poste_t(2, 'CB',  'Défenseur central', 'Axe défensif',       4,  'Défenseur',         1, 4)  FROM dual UNION ALL
    SELECT Poste_t(3, 'LB',  'Latéral gauche',    'Couloir gauche def', 3,  'Défenseur latéral', 1, 3)  FROM dual UNION ALL
    SELECT Poste_t(4, 'RB',  'Latéral droit',     'Couloir droit def',  2,  'Défenseur latéral', 1, 2)  FROM dual UNION ALL
    SELECT Poste_t(5, 'CDM', 'Milieu défensif',   'Axe milieu',         6,  'Milieu de terrain', 0, 6)  FROM dual UNION ALL
    SELECT Poste_t(6, 'CM',  'Milieu central',    'Axe milieu',         8,  'Milieu de terrain', 0, 8)  FROM dual UNION ALL
    SELECT Poste_t(7, 'CAM', 'Milieu offensif',   'Axe offensif',       10, 'Milieu offensif',   0, 10) FROM dual UNION ALL
    SELECT Poste_t(8, 'ST',  'Attaquant',         'Zone offensive',     9,  'Avant-centre',      0, 9)  FROM dual UNION ALL
    SELECT Poste_t(9, 'LW',  'Ailier gauche',     'Couloir gauche off', 11, 'Attaquant de côté', 0, 11) FROM dual UNION ALL
    SELECT Poste_t(10, 'RW', 'Ailier droit',      'Couloir droit off',  7,  'Attaquant de côté', 0, 7)  FROM dual
) src
ON (dst.poste_id = src.obj.poste_id)
WHEN MATCHED THEN
    UPDATE SET
        dst.code                  = src.obj.code,
        dst.libelle               = src.obj.libelle,
        dst.zone                  = src.obj.zone,
        dst.numero_traditionnel   = src.obj.numero_traditionnel,
        dst.role_specialise       = src.obj.role_specialise,
        dst.est_obligatoire       = src.obj.est_obligatoire,
        dst.niveau_responsabilite = src.obj.niveau_responsabilite
WHEN NOT MATCHED THEN
    INSERT VALUES (src.obj);

COMMIT;

-- Fin du script 25_insert_poste.sql