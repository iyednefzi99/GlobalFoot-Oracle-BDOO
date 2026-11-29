-- ============================================================================
-- SCRIPT : Interrogation de la base objet (TREAT, VALUE, IS OF, REF)
-- Projet : GlobalFoot (Oracle Objet-relationnel / SQL3)
-- Réf. : Oracle Corp. (2023) Object-Relational Developer's Guide; Date (2004) Intro. to Database Systems; Booch et al. (2005) UML User Guide.
-- Critère : Interrogation de la base objet
-- ============================================================================

SET SERVEROUTPUT ON;
SET LINESIZE 250;
SET PAGESIZE 100;
SET LONG 10000;

COLUMN id_col FORMAT 999999 HEADING 'ID'
COLUMN nom_col FORMAT A25 HEADING 'NOM'
COLUMN prenom_col FORMAT A20 HEADING 'PRENOM'
COLUMN val_col FORMAT 999,999,999 HEADING 'VALEUR / BUDGET'

-- ============================================================================
-- 1. Requêtes avec IS OF - Hiérarchie de classes
-- ============================================================================

-- 1a. Tous les objets de type Joueur (sous-type de Personne)
SELECT
    VALUE(j) AS object_joueur,
    TREAT(VALUE(j) AS Joueur_t).personne_id AS id_col,
    TREAT(VALUE(j) AS Joueur_t).nom AS nom_col,
    TREAT(VALUE(j) AS Joueur_t).prenom AS prenom_col,
    TREAT(VALUE(j) AS Joueur_t).valeur_marchande AS val_col
FROM tab_joueur j
WHERE VALUE(j) IS OF (Joueur_t);

-- 1b. Tous les objets de type Arbitre (sous-type de Personne)
SELECT
    VALUE(a) AS object_arbitre,
    TREAT(VALUE(a) AS Arbitre_t).personne_id AS id_col,
    TREAT(VALUE(a) AS Arbitre_t).nom AS nom_col,
    TREAT(VALUE(a) AS Arbitre_t).prenom AS prenom_col,
    TREAT(VALUE(a) AS Arbitre_t).niveau_arbitre AS niveau_arbitre
FROM tab_arbitre a
WHERE VALUE(a) IS OF (Arbitre_t);

-- 1c. Tous les objets de type Entraîneur (sous-type de Personne)
SELECT
    VALUE(e) AS object_entraineur,
    TREAT(VALUE(e) AS Entraineur_t).personne_id AS id_col,
    TREAT(VALUE(e) AS Entraineur_t).nom AS nom_col,
    TREAT(VALUE(e) AS Entraineur_t).prenom AS prenom_col,
    TREAT(VALUE(e) AS Entraineur_t).licence_entrainement AS licence_entrainement
FROM tab_entraineur e
WHERE VALUE(e) IS OF (Entraineur_t);

-- 1d. Tous les objets de type AssistantArbitrage (sous-type de Personne)
SELECT
    VALUE(a) AS object_assistant,
    TREAT(VALUE(a) AS AssistantArbitrage_t).personne_id AS id_col,
    TREAT(VALUE(a) AS AssistantArbitrage_t).nom AS nom_col,
    TREAT(VALUE(a) AS AssistantArbitrage_t).prenom AS prenom_col,
    TREAT(VALUE(a) AS AssistantArbitrage_t).role_assistant AS role_assistant
FROM tab_assistant_arbitrage a
WHERE VALUE(a) IS OF (AssistantArbitrage_t);

-- 1e. Tous les objets de type Club (sous-type de Equipe)
SELECT
    VALUE(c) AS object_club,
    TREAT(VALUE(c) AS Club_t).equipe_id AS id_col,
    TREAT(VALUE(c) AS Club_t).nom AS nom_col,
    TREAT(VALUE(c) AS Club_t).budget AS val_col
FROM tab_club c
WHERE VALUE(c) IS OF (Club_t);

-- 1f. Tous les objets de type EquipeNationale (sous-type de Equipe)
SELECT
    VALUE(n) AS object_national,
    TREAT(VALUE(n) AS EquipeNationale_t).equipe_id AS id_col,
    TREAT(VALUE(n) AS EquipeNationale_t).nom AS nom_col,
    TREAT(VALUE(n) AS EquipeNationale_t).code_fifa AS code_fifa
FROM tab_equipe_nationale n
WHERE VALUE(n) IS OF (EquipeNationale_t);

-- 1g. Tous les objets de type Stade (sous-type de InstallationSportive)
SELECT
    VALUE(s) AS object_stade,
    TREAT(VALUE(s) AS Stade_t).installation_id AS id_col,
    TREAT(VALUE(s) AS Stade_t).nom AS nom_col,
    TREAT(VALUE(s) AS Stade_t).type_pelouse AS type_pelouse
FROM tab_stade s
WHERE VALUE(s) IS OF (Stade_t);

-- ============================================================================
-- 2. Requêtes VALUE (valeur complète de l'objet)
-- ============================================================================

-- 2a. Affichage complet des objets Personne (tous sous-types confondus)
SELECT VALUE(p) AS object_personne
FROM tab_personne p;

-- 2b. Affichage complet des objets Club (héritage de Equipe)
SELECT VALUE(c) AS object_club
FROM tab_club c
WHERE VALUE(c) IS OF (Club_t);

-- 2c. Affichage complet des objets EquipeNationale (héritage de Equipe)
SELECT VALUE(n) AS object_national
FROM tab_equipe_nationale n
WHERE VALUE(n) IS OF (EquipeNationale_t);

-- 2d. Affichage complet des objets Stade (héritage de InstallationSportive)
SELECT VALUE(s) AS object_stade
FROM tab_stade s
WHERE VALUE(s) IS OF (Stade_t);

-- 2e. Affichage complet des objets EvenementJeu
SELECT VALUE(e) AS object_evenement
FROM tab_evenement_jeu e;

-- ============================================================================
-- 3. Requêtes REF et DEREF - Classes référencées
-- ============================================================================

-- 3a. Récupérer la REF d'un joueur spécifique
SELECT REF(j) AS joueur_ref
FROM tab_joueur j
WHERE j.personne_id = 1;

-- 3b. Utiliser DEREF sur une REF pour accéder à l'objet complet
SELECT DEREF(REF(j)) AS joueur_object_deref
FROM tab_joueur j
WHERE j.personne_id = 1;

-- 3c. Joindre deux tables via REF (Match avec ses arbitres)
SELECT
    m.match_id,
    m.buts_domicile,
    m.buts_exterieur,
    DEREF(m.arbitre_ref) AS arbitre_object
FROM tab_match m
WHERE m.match_id = 1;

-- 3d. Récupérer toutes les REFs d'une collection de joueurs
SELECT REF(j) AS joueur_refs
FROM tab_joueur j
WHERE j.club_employeur_ref.equipe_id = 2;

-- 3e. Utiliser une REF dans une sous-requête pour récupérer l'objet lié
SELECT
    e.equipe_id,
    e.nom
FROM tab_equipe e
WHERE REF(e) IN (
    SELECT m.equipe_domicile_ref
    FROM tab_match m
    WHERE m.match_id = 1
);

-- ============================================================================
-- 4. Requêtes combinées (TREAT + REF + IS OF)
-- ============================================================================

-- 4a. Afficher les arbitres d'un match avec TREAT sur la REF
SELECT
    m.match_id,
    TREAT(DEREF(m.arbitre_ref) AS Arbitre_t).nom AS arbitre_nom,
    TREAT(DEREF(m.arbitre_ref) AS Arbitre_t).prenom AS arbitre_prenom,
    TREAT(DEREF(m.arbitre_ref) AS Arbitre_t).niveau_arbitre AS niveau
FROM tab_match m
WHERE m.match_id = 1;

-- 4b. Liste des joueurs d'un club avec leurs postes via TREAT et IS OF
SELECT
    TREAT(VALUE(j) AS Joueur_t).personne_id AS id_col,
    TREAT(VALUE(j) AS Joueur_t).nom AS nom_col,
    TREAT(VALUE(j) AS Joueur_t).prenom AS prenom_col,
    TREAT(VALUE(j) AS Joueur_t).maillot_club AS maillot_club
FROM tab_joueur j
WHERE VALUE(j) IS OF (Joueur_t)
  AND TREAT(VALUE(j) AS Joueur_t).club_employeur_ref.equipe_id = 2;

-- 4c. Compter les objets par sous-type dans la hiérarchie Personne
SELECT
    CASE
        WHEN VALUE(p) IS OF (ONLY Joueur_t) THEN 'Joueur'
        WHEN VALUE(p) IS OF (ONLY Entraineur_t) THEN 'Entraineur'
        WHEN VALUE(p) IS OF (ONLY Arbitre_t) THEN 'Arbitre'
        WHEN VALUE(p) IS OF (ONLY AssistantArbitrage_t) THEN 'AssistantArbitrage'
        WHEN VALUE(p) IS OF (ONLY Dirigeant_t) THEN 'Dirigeant'
        ELSE TREAT(VALUE(p) AS Personne_t).nom
    END AS type_personne,
    COUNT(*) AS nombre
FROM tab_personne p
GROUP BY
    CASE
        WHEN VALUE(p) IS OF (ONLY Joueur_t) THEN 'Joueur'
        WHEN VALUE(p) IS OF (ONLY Entraineur_t) THEN 'Entraineur'
        WHEN VALUE(p) IS OF (ONLY Arbitre_t) THEN 'Arbitre'
        WHEN VALUE(p) IS OF (ONLY AssistantArbitrage_t) THEN 'AssistantArbitrage'
        WHEN VALUE(p) IS OF (ONLY Dirigeant_t) THEN 'Dirigeant'
        ELSE TREAT(VALUE(p) AS Personne_t).nom
    END;

-- ============================================================================
-- 5. Requêtes sur les stades et compétitions
-- ============================================================================

-- 5a. Liste des stades avec leur ville via DEREF
SELECT
    s.installation_id,
    s.nom AS stade_nom,
    s.capacite,
    DEREF(s.ville_ref).nom AS ville
FROM tab_stade s;

-- 5b. Liste des compétitions avec leur confédération via DEREF
SELECT
    c.competition_id,
    c.nom AS competition_name,
    DEREF(c.confederation_ref).nom AS confederation
FROM tab_competition c;

-- Fin du script 120_queries_object.sql