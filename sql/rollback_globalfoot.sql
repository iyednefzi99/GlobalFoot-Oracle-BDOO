-- ============================================================================
-- SCRIPT DE ROLLBACK - GLOBALFOOT (Complet et sécurisé)
-- Projet : GlobalFoot (Oracle Objet-relationnel / SQL3)
-- Réf. : Oracle Corp. (2023) Object-Relational Developer's Guide; Date (2004) Intro. to Database Systems; Booch et al. (2005) UML User Guide.
-- ATTENTION : Supprime tous les objets du schéma courant et l'utilisateur
--             GLOBALFOOT (si exécuté depuis un compte privilégié).
-- ============================================================================

SET SERVEROUTPUT ON;
SET DEFINE OFF;

PROMPT ============================================================================
PROMPT  DEBUT DU ROLLBACK - GLOBALFOOT
PROMPT ============================================================================

-- ----------------------------------------------------------------------------
-- 1. SUPPRESSION DES TRIGGERS
-- ----------------------------------------------------------------------------
PROMPT Suppression des triggers...
BEGIN
    FOR rec IN (SELECT trigger_name FROM user_triggers ORDER BY trigger_name) LOOP
        BEGIN
            EXECUTE IMMEDIATE 'DROP TRIGGER ' || rec.trigger_name;
        EXCEPTION
            WHEN OTHERS THEN
                DBMS_OUTPUT.PUT_LINE('[INFO] Trigger ' || rec.trigger_name || ' : ' || SQLERRM);
        END;
    END LOOP;
END;
/

-- ----------------------------------------------------------------------------
-- 2. SUPPRESSION DES VUES OBJET
-- ----------------------------------------------------------------------------
PROMPT Suppression des vues objet...
BEGIN
    FOR rec IN (SELECT view_name FROM user_views ORDER BY view_name) LOOP
        BEGIN
            EXECUTE IMMEDIATE 'DROP VIEW ' || rec.view_name;
        EXCEPTION
            WHEN OTHERS THEN
                DBMS_OUTPUT.PUT_LINE('[INFO] Vue ' || rec.view_name || ' : ' || SQLERRM);
        END;
    END LOOP;
END;
/

-- ----------------------------------------------------------------------------
-- 3. SUPPRESSION DES TABLES (TOUTES LES TABLES DU SCHÉMA COURANT)
-- ----------------------------------------------------------------------------
PROMPT Suppression des tables...
BEGIN
    FOR rec IN (SELECT table_name FROM user_tables ORDER BY table_name DESC) LOOP
        BEGIN
            EXECUTE IMMEDIATE 'DROP TABLE "' || rec.table_name || '" CASCADE CONSTRAINTS PURGE';
        EXCEPTION
            WHEN OTHERS THEN
                DBMS_OUTPUT.PUT_LINE('[INFO] Table ' || rec.table_name || ' : ' || SQLERRM);
        END;
    END LOOP;
END;
/

-- ----------------------------------------------------------------------------
-- 4. SUPPRESSION DES TYPES OBJET ET COLLECTIONS (MULTI-PASSES)
-- ----------------------------------------------------------------------------
PROMPT Suppression des types...
DECLARE
    v_dropped NUMBER;
    v_pass    NUMBER := 0;
BEGIN
    LOOP
        v_pass    := v_pass + 1;
        v_dropped := 0;

        FOR rec IN (SELECT type_name FROM user_types ORDER BY type_name DESC) LOOP
            BEGIN
                EXECUTE IMMEDIATE 'DROP TYPE "' || rec.type_name || '" FORCE';
                v_dropped := v_dropped + 1;
            EXCEPTION
                WHEN OTHERS THEN
                    NULL;
            END;
        END LOOP;

        EXIT WHEN v_dropped = 0 OR v_pass >= 10;
    END LOOP;

    FOR rec IN (SELECT type_name FROM user_types ORDER BY type_name) LOOP
        DBMS_OUTPUT.PUT_LINE('[WARN] Type restant : ' || rec.type_name);
    END LOOP;
END;
/

-- ----------------------------------------------------------------------------
-- 5. SUPPRESSION DES SÉQUENCES
-- ----------------------------------------------------------------------------
PROMPT Suppression des séquences...
BEGIN
    FOR rec IN (SELECT sequence_name FROM user_sequences ORDER BY sequence_name) LOOP
        BEGIN
            EXECUTE IMMEDIATE 'DROP SEQUENCE "' || rec.sequence_name || '"';
        EXCEPTION
            WHEN OTHERS THEN
                DBMS_OUTPUT.PUT_LINE('[INFO] Séquence ' || rec.sequence_name || ' : ' || SQLERRM);
        END;
    END LOOP;
END;
/

-- ----------------------------------------------------------------------------
-- 6. VÉRIFICATION DU SCHÉMA COURANT
-- ----------------------------------------------------------------------------
SELECT object_type, COUNT(*) AS nb_objets
FROM user_objects
GROUP BY object_type
ORDER BY object_type;

-- ----------------------------------------------------------------------------
-- 7. SUPPRESSION DE L'UTILISATEUR GLOBALFOOT (À LANCER EN SYS / SYSTEM)
-- ----------------------------------------------------------------------------
PROMPT Suppression de l'utilisateur GLOBALFOOT (si connecté en administrateur)...
BEGIN
    IF USER != 'GLOBALFOOT' THEN
        EXECUTE IMMEDIATE 'DROP USER globalfoot CASCADE';
        DBMS_OUTPUT.PUT_LINE('[OK] Utilisateur GLOBALFOOT supprimé.');
    ELSE
        DBMS_OUTPUT.PUT_LINE('[INFO] Connecté en tant que GLOBALFOOT : reconnectez-vous en SYS/SYSTEM pour exécuter DROP USER globalfoot CASCADE.');
    END IF;
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('[INFO] DROP USER globalfoot : ' || SQLERRM);
END;
/

PROMPT ============================================================================
PROMPT  ROLLBACK TERMINÉ
PROMPT ============================================================================

-- Fin du script rollback_globalfoot.sql
