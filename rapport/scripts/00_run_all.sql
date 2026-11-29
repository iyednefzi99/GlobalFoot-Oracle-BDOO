-- ============================================================================
-- SCRIPT MAÎTRE D'EXÉCUTION COMPLÈTE - GLOBALFOOT
-- Projet : GlobalFoot (Oracle Objet-relationnel / SQL3)
-- Exécute tous les scripts dans l'ordre des dépendances
-- ============================================================================

SET SERVEROUTPUT ON;
SET DEFINE OFF;

PROMPT ============================================================================
PROMPT  DÉBUT DE L'EXÉCUTION COMPLÈTE - GLOBALFOOT
PROMPT ============================================================================

-- ============================================================================
-- ÉTAPE 1 : CRÉATION UTILISATEUR ET DROITS
-- ============================================================================
PROMPT ---
PROMPT ÉTAPE 1 : Création utilisateur et droits
PROMPT ---

@01_create_user_globalfoot.sql

-- ============================================================================
-- ÉTAPE 2 : CRÉATION DES TYPES OBJETS ET TABLES
-- ============================================================================
PROMPT ---
PROMPT ÉTAPE 2 : Création des types et tables objets
PROMPT ---

@02_creation_types_tables_contraintes_ref.sql

-- ============================================================================
-- ÉTAPE 3 : CRÉATION DES CORPS DE TYPES (MÉTHODES)
-- ============================================================================
PROMPT ---
PROMPT ÉTAPE 3 : Création des corps de types (méthodes)
PROMPT ---

@03_createclass.sql

-- ============================================================================
-- ÉTAPE 4 : TRIGGERS D'INTÉGRITÉ MÉTIER ET CLÉ PRIMAIRE
-- ============================================================================
PROMPT ---
PROMPT ÉTAPE 4 : Création des triggers d'intégrité métier
PROMPT ---

@04_triggers.sql

-- ============================================================================
-- ÉTAPE 5 : INSERTION DES DONNÉES (ORDRE DES DÉPENDANCES)
-- ============================================================================
PROMPT ---
PROMPT ÉTAPE 5 : Insertion des données de test
PROMPT ---

@insert_data/00_run_all_insert.sql

-- ============================================================================
-- ÉTAPE 6 : VÉRIFICATION FINALE
-- ============================================================================
PROMPT ---
PROMPT ÉTAPE 6 : Vérification finale de la base
PROMPT ---

@00_verify_conformity.sql

-- ============================================================================
-- FIN
-- ============================================================================

PROMPT ============================================================================
PROMPT  EXÉCUTION COMPLÈTE TERMINÉE AVEC SUCCÈS
PROMPT ============================================================================

-- Fin du script 00_run_all.sql
