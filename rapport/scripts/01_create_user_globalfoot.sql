-- ============================================================================
-- SCRIPT : Création utilisateur Oracle et droits
-- Projet : GlobalFoot (Oracle Objet-relationnel / SQL3)
-- Réf. : Oracle Corp. (2023) Object-Relational Developer's Guide; Date (2004) Intro. to Database Systems; Booch et al. (2005) UML User Guide.
-- Critère : Création utilisateur globalfoot + droits (CONNECT, RESOURCE, CREATE VIEW)
-- ============================================================================

-- 1. Autoriser l'utilisation de noms d'utilisateurs sans préfixe C##
ALTER SESSION SET "_ORACLE_SCRIPT"=true;

-- 2. Créer le nouveau compte
DROP USER globalfoot CASCADE;
CREATE USER globalfoot IDENTIFIED BY "GlobalFoot_ObjDB_2026!";

-- 3. Attribuer les droits nécessaires au projet
GRANT CONNECT, RESOURCE, CREATE VIEW TO globalfoot;
GRANT CREATE TYPE TO globalfoot;
GRANT CREATE PROCEDURE TO globalfoot;
GRANT CREATE SEQUENCE TO globalfoot;
GRANT UNLIMITED TABLESPACE TO globalfoot;

ALTER USER globalfoot QUOTA UNLIMITED ON USERS;

-- Fin du script 01_create_user_globalfoot.sql