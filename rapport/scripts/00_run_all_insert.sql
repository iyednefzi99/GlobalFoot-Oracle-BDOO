-- ============================================================================
-- SCRIPT : Exécution maître — INSERT toutes les données
-- Projet : GlobalFoot (Oracle Objet-relationnel / SQL3)
-- Réf. : Oracle Corp. (2023) Object-Relational Developer's Guide; Date (2004) Intro. to Database Systems; Booch et al. (2005) UML User Guide.
-- Ordre : Respecte les dépendances entre tables (REF et SCOPE FOR)
-- ============================================================================

SET SERVEROUTPUT ON;

PROMPT ============================================================================
PROMPT  DEBUT DE L'ALIMENTATION DE LA BASE GLOBALFOOT
PROMPT ============================================================================

-- ============================================================================
-- PHASE 1 : PACKAGE 1 — GOUVERNANCE & INSTITUTIONS
-- (Aucune dépendance externe)
-- ============================================================================

PROMPT --- Insertion Package 1 : Gouvernance & Institutions ---

@01_insert_confederation.sql
@02_insert_association_nationale.sql
@03_insert_ville.sql
@04_insert_ligue.sql
@05_insert_commission_discipline.sql
@06_insert_commission_arbitrage.sql
@07_insert_organe_antidopage.sql
@08_insert_ligue_continentale.sql

-- ============================================================================
-- PHASE 2 : PACKAGE 5 — COMPETITIONS (partie sans dépendance Match)
-- (Depends on Package 1)
-- ============================================================================

PROMPT --- Insertion Package 5 : Championnats & Coupes ---

@30_insert_championnat.sql
@31_insert_coupe.sql
@32_insert_type_match.sql

-- ============================================================================
-- PHASE 3 : PACKAGE 4 — CLUBS & EQUIPES NATIONALES
-- (Depends on Package 1, Package 5)
-- ============================================================================

PROMPT --- Insertion Package 4 : Clubs & Équipes Nationales ---

@23_insert_club.sql
@24_insert_equipe_nationale.sql
@25_insert_poste.sql

-- ============================================================================
-- PHASE 4 : PACKAGE 2 — INFRASTRUCTURES
-- (Depends on Package 1, Package 4)
-- ============================================================================

PROMPT --- Insertion Package 2 : Infrastructures & Équipements ---

@09_insert_stade.sql
@10_insert_centre_entrainement.sql
@11_insert_academie_jeunesse.sql
@12_insert_salle_reeducation.sql
@13_insert_boutique_officielle.sql
@14_insert_musee_club.sql
@15_insert_zone_vip.sql

-- ============================================================================
-- PHASE 5 : PACKAGE 3 — PERSONNES & METIERS
-- (Depends on Package 1, Package 4)
-- ============================================================================

PROMPT --- Insertion Package 3 : Personnes & Métiers ---

@16_insert_joueur.sql
@17_insert_entraineur.sql
@18_insert_arbitre.sql
@19_insert_assistant_arbitrage.sql
@20_insert_staff_medical.sql
@21_insert_recruteur.sql
@22_insert_dirigeant.sql

-- ============================================================================
-- PHASE 6 : PACKAGE 4 — CONTRATS, TRANSFERTS, BLESSURES, EQUIPES RESERVE
-- (Depends on Package 3, Package 4)
-- ============================================================================

PROMPT --- Insertion Package 4 : Contrats, Transferts, Blessures ---

@26_insert_contrat_joueur.sql
@27_insert_transfert.sql
@28_insert_blessure.sql
@29_insert_equipe_reserve.sql

-- ============================================================================
-- PHASE 7 : PACKAGE 5 — MATCHS & STATISTIQUES
-- (Depends on Package 4, Package 5)
-- ============================================================================

PROMPT --- Insertion Package 5 : Matchs & Statistiques ---

@33_insert_match.sql
@34_insert_match_detail.sql
@35_insert_statistiques_match.sql
@36_insert_classement.sql

-- ============================================================================
-- PHASE 8 : PACKAGE 6 — EVENEMENTS DE MATCH
-- (Depends on Package 4, Package 5)
-- ============================================================================

PROMPT --- Insertion Package 6 : Événements de Match ---

@37_insert_but.sql
@38_insert_carton.sql
@39_insert_remplacement.sql
@40_insert_tir_au_but.sql
@41_insert_arbitre_video.sql
@42_insert_action_tactique.sql
@43_insert_occasion_but.sql

-- ============================================================================
-- PHASE 9 : PACKAGE 7 — PARIS SPORTIFS & FINANCE
-- (Depends on Package 4, Package 5)
-- ============================================================================

PROMPT --- Insertion Package 7 : Paris Sportifs & Finance ---

@44_insert_bookmaker.sql
@45_insert_marche_pari.sql
@46_insert_cote_match.sql
@47_insert_pari_combine.sql
@48_insert_grille_pari.sql
@49_insert_historique_cote.sql
@50_insert_limite_mise.sql
@51_insert_sponsor.sql

-- ============================================================================
-- PHASE 10 : PACKAGE 8 — BILLETTERIE & ADMINISTRATION
-- (Depends on Package 3, Package 4, Package 5, Package 7)
-- ============================================================================

PROMPT --- Insertion Package 8 : Billetterie & Administration ---

@52_insert_equipementier.sql
@53_insert_tenue.sql
@54_insert_billet.sql
@55_insert_abonnement.sql
@56_insert_service_securite.sql
@57_insert_hospitalite_vip.sql
@58_insert_service_nutrition.sql
@59_insert_droits_media.sql

-- ============================================================================
-- FIN
-- ============================================================================

PROMPT ============================================================================
PROMPT  ALIMENTATION DE LA BASE GLOBALFOOT TERMINEE AVEC SUCCES
PROMPT ============================================================================

COMMIT;

-- Fin du script 00_run_all_insert.sql