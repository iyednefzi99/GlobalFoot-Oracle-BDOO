-- ============================================================================
-- SCRIPT DE ROLLBACK - GLOBALFOOT
-- Projet : GlobalFoot (Oracle Objet-relationnel / SQL3)
-- Ce script supprime tous les objets créés par les scripts de déploiement
-- ATTENTION : Toutes les données seront perdues irréversiblement
-- ============================================================================

SET SERVEROUTPUT ON;
SET DEFINE OFF;

PROMPT ============================================================================
PROMPT  DEBUT DU ROLLBACK - GLOBALFOOT
PROMPT ============================================================================

-- --------------------------------------------------------------------------------
-- 1. SUPPRESSION DES TRIGGERS (dans l'ordre inverse de création)
-- --------------------------------------------------------------------------------

PROMPT ---
PROMPT Suppression des triggers...
PROMPT ---

BEGIN
    FOR rec IN (SELECT trigger_name FROM user_triggers ORDER BY trigger_name) LOOP
        EXECUTE IMMEDIATE 'DROP TRIGGER ' || rec.trigger_name;
    END LOOP;
END;
/
PROMPT Triggers supprimés.

-- --------------------------------------------------------------------------------
-- 2. SUPPRESSION DES VUES OBJET
-- --------------------------------------------------------------------------------

PROMPT ---
PROMPT Suppression des vues objet...
PROMPT ---

BEGIN
    FOR rec IN (SELECT view_name FROM user_views ORDER BY view_name) LOOP
        EXECUTE IMMEDIATE 'DROP VIEW ' || rec.view_name;
    END LOOP;
END;
/
PROMPT Vues supprimées.

-- --------------------------------------------------------------------------------
-- 3. SUPPRESSION DES TABLES OBJET (dans l'ordre inverse des dépendances)
-- --------------------------------------------------------------------------------

PROMPT ---
PROMPT Suppression des tables objet...
PROMPT ---

-- Tables des packages 7 et 8 (dépendances externes)
BEGIN
    FOR rec IN (SELECT table_name FROM user_tables WHERE table_name LIKE 'TAB_%' ORDER BY table_name DESC) LOOP
        EXECUTE IMMEDIATE 'DROP TABLE ' || rec.table_name || ' CASCADE CONSTRAINTS';
    END LOOP;
END;
/
PROMPT Tables supprimées.

-- --------------------------------------------------------------------------------
-- 4. SUPPRESSION DES TYPES OBJET (dans l'ordre inverse des dépendances d'héritage)
-- --------------------------------------------------------------------------------

PROMPT ---
PROMPT Suppression des types objet...
PROMPT ---

-- D'abord les sous-types (NOT FINAL), puis les super-types
BEGIN
    FOR rec IN (SELECT type_name FROM user_types WHERE type_name LIKE '%_T' ORDER BY type_name DESC) LOOP
        BEGIN
            EXECUTE IMMEDIATE 'DROP TYPE ' || rec.type_name || ' FORCE';
        EXCEPTION WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('Impossible de supprimer le type ' || rec.type_name || ' : ' || SQLERRM);
        END;
    END LOOP;
END;
/
PROMPT Types supprimés.

-- --------------------------------------------------------------------------------
-- 5. SUPPRESSION DES SÉQUENCES
-- --------------------------------------------------------------------------------

PROMPT ---
PROMPT Suppression des séquences...
PROMPT ---

BEGIN
    FOR rec IN (SELECT sequence_name FROM user_sequences ORDER BY sequence_name) LOOP
        EXECUTE IMMEDIATE 'DROP SEQUENCE ' || rec.sequence_name;
    END LOOP;
END;
/
PROMPT Séquences supprimées.

-- --------------------------------------------------------------------------------
-- 6. SUPPRESSION DE L'UTILISATEUR
-- --------------------------------------------------------------------------------

PROMPT ---
PROMPt Suppression de l'utilisateur globalfoot...
PROMPT ---

BEGIN
    EXECUTE IMMEDIATE 'DROP USER globalfoot CASCADE';
EXCEPTION WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('Impossible de supprimer l'utilisateur : ' || SQLERRM);
END;
/

-- --------------------------------------------------------------------------------
-- RÉCAPITULATIF
-- --------------------------------------------------------------------------------

PROMPT ============================================================================
PROMPT  ROLLBACK TERMINÉ
PROMPT ============================================================================
PROMPT Tous les objets GlobalFoot ont été supprimés.
PROMPT ============================================================================

-- Fin du script rollback_globalfoot.sql
