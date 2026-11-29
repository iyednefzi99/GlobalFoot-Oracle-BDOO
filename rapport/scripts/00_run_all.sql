-- ============================================================================
-- SCRIPT MAÎTRE D'EXÉCUTION COMPLÈTE - GLOBALFOOT (Complet et sécurisé)
-- Projet : GlobalFoot (Oracle Objet-relationnel / SQL3)
-- Réf. : Oracle Corp. (2023) Object-Relational Developer's Guide; Date (2004) Intro. to Database Systems; Booch et al. (2005) UML User Guide.
-- Exécute tous les scripts dans l'ordre des dépendances
-- ============================================================================

SET SERVEROUTPUT ON;
SET DEFINE OFF;
SET VERIFY OFF;
SET FEEDBACK ON;
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK;

PROMPT ============================================================================
PROMPT  DÉBUT DE L'EXÉCUTION COMPLÈTE - GLOBALFOOT
PROMPT ============================================================================

-- ============================================================================
-- ÉTAPE 1 : CRÉATION UTILISATEUR ET DROITS
-- ============================================================================
PROMPT ---
PROMPT ÉTAPE 1 : Création utilisateur et droits
PROMPT ---

@@01_create_user_globalfoot.sql

-- Si le script est lancé en SYS/SYSTEM, décommentez et adaptez la ligne suivante :
-- CONNECT globalfoot/globalfoot@&connect_string
-- SET SERVEROUTPUT ON;
-- SET DEFINE OFF;
-- WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK;

-- ============================================================================
-- ÉTAPE 2 : CRÉATION DES TYPES OBJETS ET TABLES
-- ============================================================================
PROMPT ---
PROMPT ÉTAPE 2 : Création des types et tables objets
PROMPT ---

@@02_creation_types_tables_contraintes_ref.sql

-- ============================================================================
-- ÉTAPE 3 : CRÉATION DES CORPS DE TYPES (MÉTHODES)
-- ============================================================================
PROMPT ---
PROMPT ÉTAPE 3 : Création des corps de types (méthodes)
PROMPT ---

@@03_createclass.sql

-- ============================================================================
-- ÉTAPE 4 : TRIGGERS D'INTÉGRITÉ MÉTIER ET CLÉ PRIMAIRE
-- ============================================================================
PROMPT ---
PROMPT ÉTAPE 4 : Création des triggers d'intégrité métier
PROMPT ---

@@04_triggers.sql

-- ============================================================================
-- ÉTAPE 5 : INSERTION DES DONNÉES (ORDRE DES DÉPENDANCES)
-- ============================================================================
PROMPT ---
PROMPT ÉTAPE 5 : Insertion des données de test
PROMPT ---

@@insert_data/00_run_all_insert.sql

-- ============================================================================
-- ÉTAPE 6 : VÉRIFICATION FINALE ET VALIDATION
-- ============================================================================
PROMPT ---
PROMPT ÉTAPE 6 : Vérification finale de la base
PROMPT ---

-- Collecte des statistiques pour mettre à jour NUM_ROWS
BEGIN
    DBMS_STATS.GATHER_SCHEMA_STATS(ownname => USER, estimate_percent => DBMS_STATS.AUTO_SAMPLE_SIZE);
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('[INFO] Statistiques schéma non collectées : ' || SQLERRM);
END;
/

-- Vérifier que toutes les tables existent et afficher NUM_ROWS
SELECT table_name, num_rows
FROM user_tables
ORDER BY table_name;

-- Compter le nombre total de tables
SELECT COUNT(*) AS nombre_tables FROM user_tables;

-- Vérifier les objets créés
SELECT object_type, COUNT(*) AS nb_objets
FROM user_objects
WHERE object_type IN ('TYPE', 'TYPE BODY', 'TABLE', 'TRIGGER', 'VIEW', 'SEQUENCE')
GROUP BY object_type
ORDER BY object_type;

-- Vérifier qu'aucun objet n'est INVALID
SELECT object_name, object_type, status
FROM user_objects
WHERE status = 'INVALID'
ORDER BY object_type, object_name;

COMMIT;

WHENEVER SQLERROR CONTINUE;

PROMPT ============================================================================
PROMPT  EXÉCUTION COMPLÈTE TERMINÉE AVEC SUCCÈS
PROMPT ============================================================================

