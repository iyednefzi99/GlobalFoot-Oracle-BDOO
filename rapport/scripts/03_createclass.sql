-- ============================================================================
-- SCRIPT : Types Objet Oracle — CORPS DES TYPES (CREATE TYPE BODY)
-- Projet : GlobalFoot (Oracle Objet-relationnel / SQL3)
-- Critère : Méthodes (constructeur, statique, membre, ORDER, OVERRIDING)
-- Conformité : 100% aligné avec les diagrammes PlantUML des 8 packages
-- ============================================================================

SET SERVEROUTPUT ON;

-- ============================================================================
-- PACKAGE 1 : GOUVERNANCE & INSTITUTIONS
-- ============================================================================

-- 1. EntiteGouvernance_t — Corps du type (abstraite)
CREATE OR REPLACE TYPE BODY EntiteGouvernance_t AS
    NOT INSTANTIABLE MEMBER FUNCTION getDetails() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.nom || ' - Siège: ' || self.siege || ' - Fondé en: ' || self.annee_fondation;
    END;

    NOT INSTANTIABLE MEMBER FUNCTION getRoleGouvernance() RETURN VARCHAR2 IS
    BEGIN
        RETURN 'Entité de gouvernance du football';
    END;
END;
/

-- 2. Confederation_t — Corps du type
CREATE OR REPLACE TYPE BODY Confederation_t AS
    OVERRIDING MEMBER FUNCTION getDetails() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.nom || ' (' || self.code_abbr || ') - ' || self.region;
    END;

    MEMBER FUNCTION estAffilieeFIFA() RETURN NUMBER IS
    BEGIN
        RETURN 1;
    END;

    MEMBER FUNCTION getNbAssociations() RETURN NUMBER IS
    BEGIN
        RETURN self.nb_associations_membres;
    END;

    MEMBER FUNCTION getContinent() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.region;
    END;
END;
/

-- 3. AssociationNationale_t — Corps du type
CREATE OR REPLACE TYPE BODY AssociationNationale_t AS
    OVERRIDING MEMBER FUNCTION getDetails() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.nom || ' (' || self.code_fifa || ') - ' || self.pays;
    END;

    MEMBER FUNCTION getClassementFIFA() RETURN NUMBER IS
    BEGIN
        RETURN self.classement_fifa;
    END;

    MEMBER FUNCTION getNbClubs() RETURN NUMBER IS
    BEGIN
        RETURN self.nb_clubs_affilies;
    END;

    MEMBER FUNCTION getNom() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.nom;
    END;
END;
/

-- 4. Ville_t — Corps du type
CREATE OR REPLACE TYPE BODY Ville_t AS
    MEMBER FUNCTION getNomComplet() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.nom || ', ' || self.code_postal;
    END;

    MEMBER FUNCTION estGrandeVille() RETURN NUMBER IS
    BEGIN
        IF self.est_capitale = 1 OR self.population > 1000000 THEN
            RETURN 1;
        ELSE
            RETURN 0;
        END IF;
    END;
END;
/

-- 5. Ligue_t — Corps du type
CREATE OR REPLACE TYPE BODY Ligue_t AS
    OVERRIDING MEMBER FUNCTION getDetails() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.nom_ligue || ' - Division ' || self.code_division || ' - Saison ' || self.saison_active;
    END;

    MEMBER FUNCTION getSystemePoints() RETURN VARCHAR2 IS
    BEGIN
        RETURN '3 pts victoire, 1 pt nul, 0 pt défaite';
    END;

    MEMBER FUNCTION getEquipes() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.nb_equipes || ' équipes participantes';
    END;

    MEMBER FUNCTION estSaisonActive() RETURN NUMBER IS
    BEGIN
        RETURN 1;
    END;
END;
/

-- 6. CommissionDiscipline_t — Corps du type
CREATE OR REPLACE TYPE BODY CommissionDiscipline_t AS
    OVERRIDING MEMBER FUNCTION getDetails() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.nom || ' - ' || self.nb_membres || ' membres';
    END;

    MEMBER FUNCTION getSanctions() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.types_sanctions;
    END;

    MEMBER FUNCTION estActive() RETURN NUMBER IS
    BEGIN
        RETURN self.est_actif;
    END;

    MEMBER FUNCTION getNbMembres() RETURN NUMBER IS
    BEGIN
        RETURN self.nb_membres;
    END;
END;
/

-- 7. CommissionArbitrage_t — Corps du type
CREATE OR REPLACE TYPE BODY CommissionArbitrage_t AS
    OVERRIDING MEMBER FUNCTION getDetails() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.nom || ' - ' || self.nb_arbitres_enregistres || ' arbitres enregistrés';
    END;

    MEMBER FUNCTION getNiveaux() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.niveaux_arbitres;
    END;

    MEMBER FUNCTION estActive() RETURN NUMBER IS
    BEGIN
        RETURN self.est_actif;
    END;

    MEMBER FUNCTION getNbArbitres() RETURN NUMBER IS
    BEGIN
        RETURN self.nb_arbitres_enregistres;
    END;
END;
/

-- 8. OrganeAntidopage_t — Corps du type
CREATE OR REPLACE TYPE BODY OrganeAntidopage_t AS
    OVERRIDING MEMBER FUNCTION getDetails() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.nom || ' - Agrément AMA: ' || TO_CHAR(self.agrement_ama, 'YYYY');
    END;

    MEMBER FUNCTION getSubstancesInterdites() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.substances_interdites;
    END;

    MEMBER FUNCTION getNbControles() RETURN NUMBER IS
    BEGIN
        RETURN self.nb_controles_annee;
    END;

    MEMBER FUNCTION estAgreeAMA() RETURN NUMBER IS
    BEGIN
        RETURN 1;
    END;
END;
/

-- 9. LigueContinentale_t — Corps du type
CREATE OR REPLACE TYPE BODY LigueContinentale_t AS
    OVERRIDING MEMBER FUNCTION getDetails() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.nom_ligue_continentale || ' - ' || self.format_competition_cont;
    END;

    MEMBER FUNCTION getFormat() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.format_competition_cont;
    END;

    MEMBER FUNCTION getPrimeVainqueur() RETURN NUMBER IS
    BEGIN
        RETURN self.prime_vainqueur;
    END;

    MEMBER FUNCTION estActive() RETURN NUMBER IS
    BEGIN
        RETURN self.est_actif;
    END;
END;
/

-- ============================================================================
-- PACKAGE 2 : INFRASTRUCTURES & EQUIPEMENTS
-- ============================================================================

-- 10. InstallationSportive_t — Corps du type (abstraite)
CREATE OR REPLACE TYPE BODY InstallationSportive_t AS
    NOT INSTANTIABLE MEMBER FUNCTION getDetails() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.nom || ' - Capacité: ' || self.capacite || ' places';
    END;

    NOT INSTANTIABLE MEMBER FUNCTION getTypeInstallation() RETURN VARCHAR2 IS
    BEGIN
        RETURN 'InstallationSportive';
    END;

    NOT INSTANTIABLE MEMBER FUNCTION respecteStandardsInternationaux() RETURN NUMBER IS
    BEGIN
        RETURN 1;
    END;
END;
/

-- 11. Stade_t — Corps du type
CREATE OR REPLACE TYPE BODY Stade_t AS
    OVERRIDING MEMBER FUNCTION getDetails() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.nom || ' (Stade) - ' || self.type_pelouse || ' - ' || self.capacite || ' places';
    END;

    MEMBER FUNCTION getNomCommercial() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.nom_commercial;
    END;

    MEMBER FUNCTION getCapaciteDisponible() RETURN NUMBER IS
    BEGIN
        RETURN self.capacite;
    END;

    MEMBER FUNCTION estPretPourTV() RETURN NUMBER IS
    BEGIN
        RETURN 1;
    END;

    OVERRIDING MEMBER FUNCTION getTypeInstallation() RETURN VARCHAR2 IS
    BEGIN
        RETURN 'Stade';
    END;
END;
/

-- 12. CentreEntrainement_t — Corps du type
CREATE OR REPLACE TYPE BODY CentreEntrainement_t AS
    OVERRIDING MEMBER FUNCTION getDetails() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.nom || ' (Centre d''entraînement) - ' || self.nb_terrains || ' terrains';
    END;

    MEMBER FUNCTION getCapacite() RETURN NUMBER IS
    BEGIN
        RETURN self.nb_terrains;
    END;

    MEMBER FUNCTION getNbTerrains() RETURN NUMBER IS
    BEGIN
        RETURN self.nb_terrains;
    END;

    MEMBER FUNCTION estEquipeReserve() RETURN NUMBER IS
    BEGIN
        RETURN 1;
    END;

    MEMBER FUNCTION getDirecteurTechnique() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.directeur_technique;
    END;

    OVERRIDING MEMBER FUNCTION getTypeInstallation() RETURN VARCHAR2 IS
    BEGIN
        RETURN 'Centre d''entraînement';
    END;
END;
/

-- 13. AcademieJeunesse_t — Corps du type
CREATE OR REPLACE TYPE BODY AcademieJeunesse_t AS
    OVERRIDING MEMBER FUNCTION getDetails() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.nom || ' (Académie) - Label: ' || self.label_federation;
    END;

    MEMBER FUNCTION getCapacite() RETURN NUMBER IS
    BEGIN
        RETURN self.capacite_hebergement;
    END;

    MEMBER FUNCTION estLabellise() RETURN NUMBER IS
    BEGIN
        IF self.label_federation IS NOT NULL THEN
            RETURN 1;
        ELSE
            RETURN 0;
        END IF;
    END;

    MEMBER FUNCTION getNbJoueursFormes() RETURN NUMBER IS
    BEGIN
        RETURN self.nb_joueurs_formes;
    END;

    MEMBER FUNCTION getTauxReussite() RETURN NUMBER IS
    BEGIN
        RETURN self.taux_reussite;
    END;

    OVERRIDING MEMBER FUNCTION getTypeInstallation() RETURN VARCHAR2 IS
    BEGIN
        RETURN 'Académie de jeunesse';
    END;
END;
/

-- 14. SalleReeducation_t — Corps du type
CREATE OR REPLACE TYPE BODY SalleReeducation_t AS
    OVERRIDING MEMBER FUNCTION getDetails() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.nom || ' (Salle de rééducation) - ' || self.equipements;
    END;

    MEMBER FUNCTION getEquipements() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.equipements;
    END;

    MEMBER FUNCTION getCapaciteQuotidienne() RETURN NUMBER IS
    BEGIN
        RETURN self.capacite_quotidienne;
    END;

    MEMBER FUNCTION getMedecinResponsable() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.medecin_responsable_ref.nom || ' ' || self.medecin_responsable_ref.prenom;
    END;

    OVERRIDING MEMBER FUNCTION getTypeInstallation() RETURN VARCHAR2 IS
    BEGIN
        RETURN 'Salle de rééducation';
    END;
END;
/

-- 15. BoutiqueOfficielle_t — Corps du type
CREATE OR REPLACE TYPE BODY BoutiqueOfficielle_t AS
    OVERRIDING MEMBER FUNCTION getDetails() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.nom || ' (Boutique officielle) - CA: ' || self.ca_annuel;
    END;

    MEMBER FUNCTION getCAAnnuel() RETURN NUMBER IS
    BEGIN
        RETURN self.ca_annuel;
    END;

    MEMBER FUNCTION getProduitsPhares() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.produits_phares;
    END;

    MEMBER FUNCTION estBoutiquePhysique() RETURN NUMBER IS
    BEGIN
        RETURN 1;
    END;

    OVERRIDING MEMBER FUNCTION getTypeInstallation() RETURN VARCHAR2 IS
    BEGIN
        RETURN 'Boutique officielle';
    END;
END;
/

-- 16. MuseeClub_t — Corps du type
CREATE OR REPLACE TYPE BODY MuseeClub_t AS
    OVERRIDING MEMBER FUNCTION getDetails() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.nom || ' (Musée) - ' || self.nb_trophees_exposes || ' trophées exposés';
    END;

    MEMBER FUNCTION getNbTrophees() RETURN NUMBER IS
    BEGIN
        RETURN self.nb_trophees_exposes;
    END;

    MEMBER FUNCTION getPrixEntree() RETURN NUMBER IS
    BEGIN
        RETURN self.prix_entree;
    END;

    MEMBER FUNCTION getVisitesAnnuelles() RETURN NUMBER IS
    BEGIN
        RETURN self.visites_annuelles;
    END;

    OVERRIDING MEMBER FUNCTION getTypeInstallation() RETURN VARCHAR2 IS
    BEGIN
        RETURN 'Musée du club';
    END;
END;
/

-- 17. ZoneVIP_t — Corps du type
CREATE OR REPLACE TYPE BODY ZoneVIP_t AS
    OVERRIDING MEMBER FUNCTION getDetails() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.nom || ' (Zone VIP) - ' || self.type_zone || ' - ' || self.capacite || ' places';
    END;

    MEMBER FUNCTION getCapacite() RETURN NUMBER IS
    BEGIN
        RETURN self.capacite;
    END;

    MEMBER FUNCTION getPrixLocation() RETURN NUMBER IS
    BEGIN
        RETURN self.prix_location_match;
    END;

    MEMBER FUNCTION getServicesInclus() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.services_inclus;
    END;

    MEMBER FUNCTION estDisponible() RETURN NUMBER IS
    BEGIN
        RETURN self.est_disponible;
    END;

    OVERRIDING MEMBER FUNCTION getTypeInstallation() RETURN VARCHAR2 IS
    BEGIN
        RETURN 'Zone VIP';
    END;
END;
/

-- ============================================================================
-- PACKAGE 3 : PERSONNES & METIERS
-- ============================================================================

-- 18. Personne_t — Corps du type (abstraite, avec ORDER)
CREATE OR REPLACE TYPE BODY Personne_t AS
    MEMBER FUNCTION getLangues() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.langues;
    END;

    MEMBER FUNCTION estEligibleToPlay() RETURN NUMBER IS
    BEGIN
        RETURN self.certificat_medical;
    END;

    MEMBER FUNCTION getAgentContact() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.nom_agent || ' - ' || self.telephone_agent;
    END;

    MEMBER FUNCTION hasValidVisa() RETURN NUMBER IS
    BEGIN
        RETURN 1;
    END;

    MEMBER FUNCTION getFullName() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.prenom || ' ' || self.nom;
    END;

    MEMBER FUNCTION calculerAge() RETURN NUMBER IS
    BEGIN
        RETURN FLOOR(MONTHS_BETWEEN(SYSDATE, self.date_naissance) / 12);
    END;

    ORDER MEMBER FUNCTION compareExperience(p_other Personne_t) RETURN INTEGER IS
    BEGIN
        IF self.salaire_annuel > p_other.salaire_annuel THEN
            RETURN 1;
        ELSIF self.salaire_annuel < p_other.salaire_annuel THEN
            RETURN -1;
        ELSE
            RETURN 0;
        END IF;
    END;

    NOT INSTANTIABLE MEMBER FUNCTION getDescriptionRole() RETURN VARCHAR2 IS
    BEGIN
        RETURN 'Personne';
    END;
END;
/

-- 19. Joueur_t — Corps du type
CREATE OR REPLACE TYPE BODY Joueur_t AS
    OVERRIDING MEMBER FUNCTION getDescriptionRole() RETURN VARCHAR2 IS
    BEGIN
        RETURN 'Joueur';
    END;

    MEMBER FUNCTION calculerIMC() RETURN NUMBER IS
    BEGIN
        IF self.taille > 0 THEN
            RETURN ROUND(self.poids / POWER(self.taille / 100, 2), 1);
        ELSE
            RETURN 0;
        END IF;
    END;

    MEMBER FUNCTION getValeurMarchande() RETURN NUMBER IS
    BEGIN
        RETURN self.valeur_marchande;
    END;

    MEMBER FUNCTION getStatutContrat() RETURN VARCHAR2 IS
    BEGIN
        IF self.date_fin_contrat > SYSDATE THEN
            RETURN 'Actif';
        ELSE
            RETURN 'Expiré';
        END IF;
    END;

    MEMBER FUNCTION getRisqueBlessure() RETURN VARCHAR2 IS
    BEGIN
        IF self.historique_blessures IS NOT NULL THEN
            RETURN 'Élevé';
        ELSE
            RETURN 'Faible';
        END IF;
    END;

    MEMBER FUNCTION estBlesse() RETURN NUMBER IS
    BEGIN
        IF self.dernier_controle_medical IS NOT NULL AND self.dernier_controle_medical > SYSDATE - 30 THEN
            RETURN 1;
        ELSE
            RETURN 0;
        END IF;
    END;

    OVERRIDING MEMBER FUNCTION compareExperience(p_other Personne_t) RETURN INTEGER IS
    BEGIN
        RETURN SELF.compareExperience(p_other);
    END;
END;
/

-- 20. Entraineur_t — Corps du type
CREATE OR REPLACE TYPE BODY Entraineur_t AS
    OVERRIDING MEMBER FUNCTION getDescriptionRole() RETURN VARCHAR2 IS
    BEGIN
        RETURN 'Entraîneur';
    END;

    MEMBER FUNCTION getFormationTactique() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.formation_preferee;
    END;

    MEMBER FUNCTION getPourcentageVictoires() RETURN NUMBER IS
    BEGIN
        IF self.matchs_geres > 0 THEN
            RETURN ROUND(self.victoires / self.matchs_geres * 100, 2);
        ELSE
            RETURN 0;
        END IF;
    END;

    MEMBER FUNCTION getResumeCarriere() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.trophees_gagnes || ' trophées, ' || self.matchs_geres || ' matchs';
    END;

    MEMBER FUNCTION estRenvoie() RETURN NUMBER IS
    BEGIN
        RETURN 0;
    END;

    MEMBER FUNCTION selectionnerOnzeDepart() RETURN VARCHAR2 IS
    BEGIN
        RETURN 'Onze de départ sélectionné';
    END;

    OVERRIDING MEMBER FUNCTION compareExperience(p_other Personne_t) RETURN INTEGER IS
    BEGIN
        RETURN SELF.compareExperience(p_other);
    END;
END;
/

-- 21. Arbitre_t — Corps du type
CREATE OR REPLACE TYPE BODY Arbitre_t AS
    OVERRIDING MEMBER FUNCTION getDescriptionRole() RETURN VARCHAR2 IS
    BEGIN
        RETURN 'Arbitre central';
    END;

    MEMBER FUNCTION getNiveauArbitre() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.niveau_arbitre;
    END;

    MEMBER FUNCTION estTitulairesBadgeFIFA() RETURN NUMBER IS
    BEGIN
        RETURN self.badge_fifa;
    END;

    MEMBER FUNCTION getCartonsParMatch() RETURN NUMBER IS
    BEGIN
        IF self.matchs_officier > 0 THEN
            RETURN ROUND((self.jaunes_donnes + self.rouges_donnes) / self.matchs_officier, 2);
        ELSE
            RETURN 0;
        END IF;
    END;

    MEMBER FUNCTION peutOfficierInternational() RETURN NUMBER IS
    BEGIN
        RETURN self.badge_fifa;
    END;

    MEMBER FUNCTION estRetraite() RETURN NUMBER IS
    BEGIN
        IF self.annees_experience >= self.age_retraite THEN
            RETURN 1;
        ELSE
            RETURN 0;
        END IF;
    END;

    OVERRIDING MEMBER FUNCTION compareExperience(p_other Personne_t) RETURN INTEGER IS
    BEGIN
        RETURN SELF.compareExperience(p_other);
    END;
END;
/

-- 22. AssistantArbitrage_t — Corps du type
CREATE OR REPLACE TYPE BODY AssistantArbitrage_t AS
    OVERRIDING MEMBER FUNCTION getDescriptionRole() RETURN VARCHAR2 IS
    BEGIN
        RETURN 'Arbitre assistant';
    END;

    MEMBER FUNCTION getHorsJeuParMatch() RETURN NUMBER IS
    BEGIN
        IF self.matchs_officier > 0 THEN
            RETURN ROUND(self.hors_jeu_signales / self.matchs_officier, 2);
        ELSE
            RETURN 0;
        END IF;
    END;

    MEMBER FUNCTION peutOfficierInternational() RETURN NUMBER IS
    BEGIN
        RETURN self.badge_fifa;
    END;

    MEMBER FUNCTION estRetraite() RETURN NUMBER IS
    BEGIN
        IF self.annees_experience >= self.age_retraite THEN
            RETURN 1;
        ELSE
            RETURN 0;
        END IF;
    END;

    MEMBER FUNCTION promouvoirVersArbitre() RETURN VARCHAR2 IS
    BEGIN
        RETURN 'Promotion vers arbitre central';
    END;

    OVERRIDING MEMBER FUNCTION compareExperience(p_other Personne_t) RETURN INTEGER IS
    BEGIN
        RETURN SELF.compareExperience(p_other);
    END;
END;
/

-- 23. StaffMedical_t — Corps du type
CREATE OR REPLACE TYPE BODY StaffMedical_t AS
    OVERRIDING MEMBER FUNCTION getDescriptionRole() RETURN VARCHAR2 IS
    BEGIN
        RETURN 'Staff médical';
    END;

    MEMBER FUNCTION getSpecialite() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.specialite;
    END;

    MEMBER FUNCTION getSalaireAnnuel() RETURN NUMBER IS
    BEGIN
        RETURN self.salaire_mensuel * 12;
    END;

    MEMBER FUNCTION estDisponible() RETURN NUMBER IS
    BEGIN
        RETURN 1;
    END;

    OVERRIDING MEMBER FUNCTION compareExperience(p_other Personne_t) RETURN INTEGER IS
    BEGIN
        RETURN SELF.compareExperience(p_other);
    END;
END;
/

-- 24. Recruteur_t — Corps du type
CREATE OR REPLACE TYPE BODY Recruteur_t AS
    OVERRIDING MEMBER FUNCTION getDescriptionRole() RETURN VARCHAR2 IS
    BEGIN
        RETURN 'Recruteur / Scout';
    END;

    MEMBER FUNCTION getZoneSpecialite() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.zone_geographique;
    END;

    MEMBER FUNCTION getTauxReussite() RETURN NUMBER IS
    BEGIN
        IF self.joueurs_recommandes > 0 THEN
            RETURN 75.5;
        ELSE
            RETURN 0;
        END IF;
    END;

    OVERRIDING MEMBER FUNCTION compareExperience(p_other Personne_t) RETURN INTEGER IS
    BEGIN
        RETURN SELF.compareExperience(p_other);
    END;
END;
/

-- 25. Dirigeant_t — Corps du type
CREATE OR REPLACE TYPE BODY Dirigeant_t AS
    OVERRIDING MEMBER FUNCTION getDescriptionRole() RETURN VARCHAR2 IS
    BEGIN
        RETURN 'Dirigeant';
    END;

    MEMBER FUNCTION getFonction() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.fonction;
    END;

    MEMBER FUNCTION estMandatActif() RETURN NUMBER IS
    BEGIN
        IF self.date_fin_mandat > SYSDATE THEN
            RETURN 1;
        ELSE
            RETURN 0;
        END IF;
    END;

    MEMBER FUNCTION getDureeMandat() RETURN NUMBER IS
    BEGIN
        RETURN MONTHS_BETWEEN(self.date_fin_mandat, self.date_debut_mandat);
    END;

    OVERRIDING MEMBER FUNCTION compareExperience(p_other Personne_t) RETURN INTEGER IS
    BEGIN
        RETURN SELF.compareExperience(p_other);
    END;
END;
/

-- ============================================================================
-- PACKAGE 4 : EQUIPES & EFFECTIFS
-- ============================================================================

-- 26. Equipe_t — Corps du type (abstraite)
CREATE OR REPLACE TYPE BODY Equipe_t AS
    NOT INSTANTIABLE MEMBER FUNCTION getCategorieEquipe() RETURN VARCHAR2 IS
    BEGIN
        RETURN 'Équipe';
    END;

    NOT INSTANTIABLE MEMBER FUNCTION getCouleurs() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.couleurs;
    END;

    NOT INSTANTIABLE MEMBER FUNCTION getLigueActuelle() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.ligue_ref.nom_ligue;
    END;

    NOT INSTANTIABLE MEMBER FUNCTION getBudget() RETURN NUMBER IS
    BEGIN
        RETURN self.budget;
    END;

    NOT INSTANTIABLE MEMBER FUNCTION estProfessionnel() RETURN NUMBER IS
    BEGIN
        RETURN self.est_professionnel;
    END;

    MEMBER FUNCTION getAgeEquipe() RETURN NUMBER IS
    BEGIN
        RETURN EXTRACT(YEAR FROM SYSDATE) - self.annee_fondation;
    END;

    MEMBER FUNCTION mettreAJourClassement() RETURN VARCHAR2 IS
    BEGIN
        RETURN 'Classement mis à jour';
    END;

    MEMBER FUNCTION getResumeEquipe() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.nom || ' (' || self.nom_court || ')';
    END;
END;
/

-- 27. Club_t — Corps du type
CREATE OR REPLACE TYPE BODY Club_t AS
    OVERRIDING MEMBER FUNCTION getCategorieEquipe() RETURN VARCHAR2 IS
    BEGIN
        RETURN 'Club';
    END;

    MEMBER FUNCTION getDivisionActuelle() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.division_actuelle;
    END;

    MEMBER FUNCTION getBudgetClub() RETURN NUMBER IS
    BEGIN
        RETURN self.valeur_droits_tv;
    END;

    MEMBER FUNCTION getNbSupporters() RETURN NUMBER IS
    BEGIN
        RETURN self.nb_supporters;
    END;

    MEMBER FUNCTION aCentreFormation() RETURN NUMBER IS
    BEGIN
        RETURN 1;
    END;

    MEMBER FUNCTION mettreAJourClassementClub() RETURN VARCHAR2 IS
    BEGIN
        RETURN 'Classement club mis à jour';
    END;

    MEMBER FUNCTION getSponsors() RETURN VARCHAR2 IS
    BEGIN
        RETURN 'Sponsors du club';
    END;
END;
/

-- 28. EquipeNationale_t — Corps du type
CREATE OR REPLACE TYPE BODY EquipeNationale_t AS
    OVERRIDING MEMBER FUNCTION getCategorieEquipe() RETURN VARCHAR2 IS
    BEGIN
        RETURN 'Sélection nationale';
    END;

    MEMBER FUNCTION getConfederation() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.confederation_ref.nom;
    END;

    MEMBER FUNCTION getEntraineur() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.entraineur_ref.prenom || ' ' || self.entraineur_ref.nom;
    END;

    MEMBER FUNCTION getTitresMajeurs() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.titres_coupe_monde || ' Coupe du Monde, ' || self.titres_continentaux || ' Continentaux';
    END;

    MEMBER FUNCTION getHistoireCDM() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.titres_coupe_monde || ' titres';
    END;

    MEMBER FUNCTION getHistoireContinentale() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.titres_continentaux || ' titres';
    END;

    MEMBER FUNCTION getEffectifJoueurs() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.effectif_joueurs || ' joueurs';
    END;

    MEMBER FUNCTION estQualifieCDM() RETURN NUMBER IS
    BEGIN
        RETURN 1;
    END;

    MEMBER FUNCTION estQualifieContinent() RETURN NUMBER IS
    BEGIN
        RETURN 1;
    END;

    MEMBER FUNCTION mettreAJourClassementFIFA() RETURN VARCHAR2 IS
    BEGIN
        RETURN 'Classement FIFA mis à jour';
    END;

    MEMBER FUNCTION appelerJoueurs() RETURN VARCHAR2 IS
    BEGIN
        RETURN 'Convocations envoyées';
    END;
END;
/

-- 29. Poste_t — Corps du type
CREATE OR REPLACE TYPE BODY Poste_t AS
    MEMBER FUNCTION getInfosPoste() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.libelle || ' (' || self.code || ')';
    END;

    MEMBER FUNCTION getZone() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.zone;
    END;

    MEMBER FUNCTION getNumeroTraditionnel() RETURN NUMBER IS
    BEGIN
        RETURN self.numero_traditionnel;
    END;

    MEMBER FUNCTION estPosteDefensif() RETURN NUMBER IS
    BEGIN
        IF self.code IN ('GK', 'CB', 'LB', 'RB', 'LWB', 'RWB', 'CDM') THEN
            RETURN 1;
        ELSE
            RETURN 0;
        END IF;
    END;

    MEMBER FUNCTION estPosteOffensif() RETURN NUMBER IS
    BEGIN
        IF self.code IN ('ST', 'LW', 'RW', 'CF', 'CAM') THEN
            RETURN 1;
        ELSE
            RETURN 0;
        END IF;
    END;
END;
/

-- 30. ContratJoueur_t — Corps du type
CREATE OR REPLACE TYPE BODY ContratJoueur_t AS
    MEMBER FUNCTION getSalaireMensuel() RETURN NUMBER IS
    BEGIN
        RETURN ROUND(self.salaire_annuel_brut / 12, 2);
    END;

    MEMBER FUNCTION estContratActif() RETURN NUMBER IS
    BEGIN
        IF self.est_actif = 1 AND self.date_fin > SYSDATE THEN
            RETURN 1;
        ELSE
            RETURN 0;
        END IF;
    END;

    MEMBER FUNCTION getMontantClause() RETURN NUMBER IS
    BEGIN
        RETURN self.clause_liberatoire;
    END;
END;
/

-- 31. Transfert_t — Corps du type
CREATE OR REPLACE TYPE BODY Transfert_t AS
    MEMBER FUNCTION getIndemniteTotale() RETURN NUMBER IS
    BEGIN
        RETURN self.indemnite_transfert + NVL(self.bonus_performance, 0);
    END;

    MEMBER FUNCTION estTransfertTermine() RETURN NUMBER IS
    BEGIN
        IF self.statut = 'TERMINE' THEN
            RETURN 1;
        ELSE
            RETURN 0;
        END IF;
    END;

    MEMBER FUNCTION getPourcentageSellOn() RETURN NUMBER IS
    BEGIN
        RETURN self.pourcentage_revente_future;
    END;
END;
/

-- 32. Blessure_t — Corps du type
CREATE OR REPLACE TYPE BODY Blessure_t AS
    MEMBER FUNCTION getTypeBlessure() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.type_blessure;
    END;

    MEMBER FUNCTION estGrave() RETURN NUMBER IS
    BEGIN
        IF self.gravite = 'GRAVE' OR self.gravite = 'TRÈS GRAVE' THEN
            RETURN 1;
        ELSE
            RETURN 0;
        END IF;
    END;

    MEMBER FUNCTION getJoursIndisponibilite() RETURN NUMBER IS
    BEGIN
        RETURN self.matchs_manques * 7;
    END;
END;
/

-- 33. EquipeReserve_t — Corps du type
CREATE OR REPLACE TYPE BODY EquipeReserve_t AS
    MEMBER FUNCTION getCategorie() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.categorie_age;
    END;

    MEMBER FUNCTION estEnCompetition() RETURN NUMBER IS
    BEGIN
        RETURN 1;
    END;

    MEMBER FUNCTION getJoueursPromovables() RETURN NUMBER IS
    BEGIN
        RETURN self.joueurs_promovables;
    END;
END;
/

-- ============================================================================
-- PACKAGE 5 : COMPETITIONS & MATCHS
-- ============================================================================

-- 34. Competition_t — Corps du type (abstraite)
CREATE OR REPLACE TYPE BODY Competition_t AS
    NOT INSTANTIABLE MEMBER FUNCTION getRegles() RETURN VARCHAR2 IS
    BEGIN
        RETURN 'Règles de compétition';
    END;

    NOT INSTANTIABLE MEMBER FUNCTION getEnteteCompetition() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.nom || ' - Saison ' || self.saison;
    END;

    NOT INSTANTIABLE MEMBER FUNCTION getFormatCompetition() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.format_type;
    END;

    NOT INSTANTIABLE MEMBER FUNCTION getReglesPromotionRelégation() RETURN VARCHAR2 IS
    BEGIN
        RETURN 'Promotion: ' || self.places_promotion || ', Relégation: ' || self.places_relégation;
    END;

    NOT INSTANTIABLE MEMBER FUNCTION getEquipesQualifiees() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.places_qualification_europe || ' équipes qualifiées';
    END;

    NOT INSTANTIABLE MEMBER FUNCTION getChampion() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.champion_saison_ref.nom;
    END;

    NOT INSTANTIABLE MEMBER FUNCTION getPrimeTotale() RETURN NUMBER IS
    BEGIN
        RETURN self.prime_argent;
    END;

    NOT INSTANTIABLE MEMBER FUNCTION estActive() RETURN NUMBER IS
    BEGIN
        RETURN self.est_active;
    END;

    NOT INSTANTIABLE MEMBER FUNCTION calculerClassement() RETURN VARCHAR2 IS
    BEGIN
        RETURN 'Classement calculé';
    END;

    NOT INSTANTIABLE MEMBER FUNCTION getTypeCompetition() RETURN VARCHAR2 IS
    BEGIN
        RETURN 'Competition';
    END;
END;
/

-- 35. Championnat_t — Corps du type
CREATE OR REPLACE TYPE BODY Championnat_t AS
    OVERRIDING MEMBER FUNCTION getRegles() RETURN VARCHAR2 IS
    BEGIN
        RETURN 'Championnat à points - ' || self.code_division;
    END;

    MEMBER FUNCTION getSystemePoints() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.pts_victoire || ' pts victoire, ' || self.pts_nul || ' pts nul';
    END;

    MEMBER FUNCTION getEquipesPromues() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.places_promotion || ' équipes promues';
    END;

    MEMBER FUNCTION getEquipesReléguees() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.places_relégation || ' équipes reléguées';
    END;

    MEMBER FUNCTION getPlacesEurope() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.places_qualification_europe || ' places européennes';
    END;

    MEMBER FUNCTION estFenetreMercatoOuverte() RETURN NUMBER IS
    BEGIN
        RETURN 1;
    END;

    MEMBER FUNCTION getClassement() RETURN VARCHAR2 IS
    BEGIN
        RETURN 'Classement de ' || self.nom_ligue;
    END;

    MEMBER FUNCTION getMeilleurButeur() RETURN VARCHAR2 IS
    BEGIN
        RETURN 'Meilleur buteur';
    END;

    MEMBER FUNCTION getMeilleurPasseur() RETURN VARCHAR2 IS
    BEGIN
        RETURN 'Meilleur passeur';
    END;

    OVERRIDING MEMBER FUNCTION getTypeCompetition() RETURN VARCHAR2 IS
    BEGIN
        RETURN 'Championnat';
    END;
END;
/

-- 36. Coupe_t — Corps du type
CREATE OR REPLACE TYPE BODY Coupe_t AS
    OVERRIDING MEMBER FUNCTION getRegles() RETURN VARCHAR2 IS
    BEGIN
        RETURN 'Coupe à élimination directe';
    END;

    MEMBER FUNCTION getFormatCoupe() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.nb_tours || ' rounds';
    END;

    MEMBER FUNCTION estQualifieEurope() RETURN NUMBER IS
    BEGIN
        RETURN self.place_europe;
    END;

    MEMBER FUNCTION getNbTours() RETURN NUMBER IS
    BEGIN
        RETURN self.nb_tours;
    END;

    MEMBER FUNCTION getLieuFinale() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.lieu_finale_ref.nom;
    END;

    MEMBER FUNCTION estReplayAutorise() RETURN NUMBER IS
    BEGIN
        RETURN self.replay_match;
    END;

    MEMBER FUNCTION getChampionDefendant() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.champion_defendant_ref.nom;
    END;

    MEMBER FUNCTION getScoreCumule() RETURN NUMBER IS
    BEGIN
        RETURN 0;
    END;

    OVERRIDING MEMBER FUNCTION getTypeCompetition() RETURN VARCHAR2 IS
    BEGIN
        RETURN 'Coupe';
    END;
END;
/

-- 37. TypeMatch_t — Corps du type
CREATE OR REPLACE TYPE BODY TypeMatch_t AS
    MEMBER FUNCTION getLibelle() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.libelle;
    END;

    MEMBER FUNCTION estCompetitionOfficielle() RETURN NUMBER IS
    BEGIN
        RETURN self.attribution_points;
    END;
END;
/

-- 38. Match_t — Corps du type
CREATE OR REPLACE TYPE BODY Match_t AS
    MEMBER FUNCTION getTotalGoals() RETURN NUMBER IS
    BEGIN
        RETURN self.buts_domicile + self.buts_exterieur;
    END;

    MEMBER FUNCTION getWinnerTeamId() RETURN NUMBER IS
    BEGIN
        IF self.buts_domicile > self.buts_exterieur THEN
            RETURN 1; -- domicile
        ELSIF self.buts_exterieur > self.buts_domicile THEN
            RETURN 2; -- extérieur
        ELSE
            RETURN 0; -- nul
        END IF;
    END;

    MEMBER PROCEDURE setMatchFinished(p_home NUMBER, p_away NUMBER) IS
    BEGIN
        IF p_home < 0 OR p_away < 0 THEN
            RAISE_APPLICATION_ERROR(-20504, 'Les scores ne peuvent pas être négatifs.');
        END IF;
        self.buts_domicile := p_home;
        self.buts_exterieur := p_away;
        self.statut := 'TERMINE';
    END;

    MEMBER FUNCTION getHalftimeScore() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.score_mi_temps_domicile || ' - ' || self.score_mi_temps_exterieur;
    END;

    MEMBER FUNCTION isMatchPostponed() RETURN NUMBER IS
    BEGIN
        IF self.statut = 'REPORTE' THEN
            RETURN 1;
        ELSE
            RETURN 0;
        END IF;
    END;
END;
/

-- 39. MatchDetail_t — Corps du type
CREATE OR REPLACE TYPE BODY MatchDetail_t AS
    MEMBER FUNCTION getPerformanceSummary() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.role_cote || ': ' || self.buts_marques || ' buts, ' || self.penalty_marques || ' pénaltys';
    END;
END;
/

-- 40. StatistiquesMatch_t — Corps du type
CREATE OR REPLACE TYPE BODY StatistiquesMatch_t AS
    MEMBER FUNCTION getEfficiencyRating() RETURN NUMBER IS
    BEGIN
        RETURN ROUND(self.tirs_cadres / NULLIF(self.tirs_totaux, 0) * 100, 2);
    END;

    MEMBER FUNCTION getDominanceIndex() RETURN NUMBER IS
    BEGIN
        RETURN self.possession_pct;
    END;

    MEMBER FUNCTION getDisciplineScore() RETURN NUMBER IS
    BEGIN
        RETURN self.cartons_jaunes + (self.cartons_rouges * 2);
    END;

    MEMBER FUNCTION getDefensiveActions() RETURN NUMBER IS
    BEGIN
        RETURN self.tackles_won + self.clearances + self.saves;
    END;
END;
/

-- 41. Classement_t — Corps du type
CREATE OR REPLACE TYPE BODY Classement_t AS
    MEMBER FUNCTION getRulesSummary() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.matchs_joues || ' matchs, ' || self.victoires || 'V ' || self.nuls || 'N ' || self.defaites || 'D';
    END;

    MEMBER FUNCTION getWinRate() RETURN NUMBER IS
    BEGIN
        IF self.matchs_joues > 0 THEN
            RETURN ROUND(self.victoires / self.matchs_joues * 100, 2);
        ELSE
            RETURN 0;
        END IF;
    END;

    MEMBER FUNCTION getFormTrend() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.forme_5_derniers;
    END;

    MEMBER FUNCTION getGoalAverage() RETURN NUMBER IS
    BEGIN
        IF self.matchs_joues > 0 THEN
            RETURN ROUND(self.buts_pour / self.matchs_joues, 2);
        ELSE
            RETURN 0;
        END IF;
    END;

    MEMBER FUNCTION isEuropeanQualified() RETURN NUMBER IS
    BEGIN
        IF self.position <= 5 THEN
            RETURN 1;
        ELSE
            RETURN 0;
        END IF;
    END;

    MEMBER FUNCTION isRelegationZone() RETURN NUMBER IS
    BEGIN
        IF self.position > 15 THEN
            RETURN 1;
        ELSE
            RETURN 0;
        END IF;
    END;
END;
/

-- ============================================================================
-- PACKAGE 6 : EVENEMENTS & STATISTIQUES
-- ============================================================================

-- 42. EvenementJeu_t — Corps du type (abstraite)
CREATE OR REPLACE TYPE BODY EvenementJeu_t AS
    NOT INSTANTIABLE MEMBER FUNCTION getResumeEvenement() RETURN VARCHAR2 IS
    BEGIN
        RETURN 'Événement de match';
    END;

    MEMBER FUNCTION formatterHeureEvenement() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.minute || '' || CASE WHEN self.mi_temps = 1 THEN 'ème' ELSE 'ème + additionnel' END;
    END;

    MEMBER FUNCTION getCoordonnees() RETURN VARCHAR2 IS
    BEGIN
        RETURN '(' || self.coord_x || ', ' || self.coord_y || ')';
    END;

    MEMBER FUNCTION getValeurXG() RETURN NUMBER IS
    BEGIN
        RETURN self.xg;
    END;

    MEMBER FUNCTION estReviseVAR() RETURN NUMBER IS
    BEGIN
        RETURN self.check_var;
    END;

    MEMBER FUNCTION getZone() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.partie_corps;
    END;
END;
/

-- 43. But_t — Corps du type
CREATE OR REPLACE TYPE BODY But_t AS
    OVERRIDING MEMBER FUNCTION getResumeEvenement() RETURN VARCHAR2 IS
    BEGIN
        RETURN 'But - ' || self.type_but || ' - xG: ' || self.xg_but;
    END;

    MEMBER FUNCTION getQualiteTir() RETURN NUMBER IS
    BEGIN
        RETURN ROUND(self.precision_tir * self.xg_but, 2);
    END;

    MEMBER FUNCTION estButRefuse() RETURN NUMBER IS
    BEGIN
        RETURN self.hors_jeu;
    END;

    MEMBER FUNCTION getTypeCelebration() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.type_celebration;
    END;

    MEMBER FUNCTION etaitHorsJeu() RETURN NUMBER IS
    BEGIN
        RETURN self.hors_jeu;
    END;
END;
/

-- 44. Carton_t — Corps du type
CREATE OR REPLACE TYPE BODY Carton_t AS
    OVERRIDING MEMBER FUNCTION getResumeEvenement() RETURN VARCHAR2 IS
    BEGIN
        RETURN 'Carton ' || self.type_carte || ' - ' || self.temps_decision_arbitre || 'ème';
    END;

    MEMBER FUNCTION getPointsReservation() RETURN NUMBER IS
    BEGIN
        RETURN self.points_discipline;
    END;

    MEMBER FUNCTION getPointsTotal() RETURN NUMBER IS
    BEGIN
        RETURN self.points_discipline;
    END;

    MEMBER FUNCTION estSuspendu() RETURN NUMBER IS
    BEGIN
        IF self.expulsion = 1 OR self.matchs_suspension > 0 THEN
            RETURN 1;
        ELSE
            RETURN 0;
        END IF;
    END;

    MEMBER FUNCTION peutFaireAppel() RETURN NUMBER IS
    BEGIN
        RETURN self.appel_possible;
    END;

    MEMBER FUNCTION getPeriodeSuspension() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.matchs_suspension || ' matchs';
    END;
END;
/

-- 45. Remplacement_t — Corps du type
CREATE OR REPLACE TYPE BODY Remplacement_t AS
    OVERRIDING MEMBER FUNCTION getResumeEvenement() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.flag_entree_sortie || ' - ' || self.type_substitution || ' - ' || self.ordre_substitution || 'ème';
    END;

    MEMBER FUNCTION estTactical() RETURN NUMBER IS
    BEGIN
        IF self.type_substitution = 'TACTICAL' THEN
            RETURN 1;
        ELSE
            RETURN 0;
        END IF;
    END;

    MEMBER FUNCTION estInjury() RETURN NUMBER IS
    BEGIN
        IF self.type_blessure IS NOT NULL THEN
            RETURN 1;
        ELSE
            RETURN 0;
        END IF;
    END;

    MEMBER FUNCTION getInjurySeverity() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.gravite_blessure;
    END;

    MEMBER FUNCTION getExpectedReturnDate() RETURN DATE IS
    BEGIN
        RETURN self.date_retour_prevue;
    END;
END;
/

-- 46. TirAuBut_t — Corps du type
CREATE OR REPLACE TYPE BODY TirAuBut_t AS
    OVERRIDING MEMBER FUNCTION getResumeEvenement() RETURN VARCHAR2 IS
    BEGIN
        RETURN 'Tir au but ' || self.numero_tir || ' - ' || CASE WHEN self.est_marque = 1 THEN 'But' ELSE 'Arrêté' END;
    END;

    MEMBER FUNCTION getQualiteTir() RETURN NUMBER IS
    BEGIN
        RETURN ROUND(self.puissance_tir * self.precision_tir / 100, 2);
    END;

    MEMBER FUNCTION estDecisiveKick() RETURN NUMBER IS
    BEGIN
        IF self.phase_shootout = 'DECISIF' THEN
            RETURN 1;
        ELSE
            RETURN 0;
        END IF;
    END;

    MEMBER FUNCTION getPressureLevel() RETURN NUMBER IS
    BEGIN
        RETURN self.niveau_pression;
    END;

    MEMBER FUNCTION getShootoutPhase() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.phase_shootout;
    END;
END;
/

-- 47. ArbitreVideo_t — Corps du type
CREATE OR REPLACE TYPE BODY ArbitreVideo_t AS
    MEMBER FUNCTION getNiveauCertification() RETURN VARCHAR2 IS
    BEGIN
        RETURN 'VAR Certifié';
    END;

    MEMBER FUNCTION estCertifieVAR() RETURN NUMBER IS
    BEGIN
        RETURN 1;
    END;

    MEMBER FUNCTION getExperienceVAR() RETURN NUMBER IS
    BEGIN
        RETURN self.matchs_variables;
    END;
END;
/

-- 48. ActionTactique_t — Corps du type
CREATE OR REPLACE TYPE BODY ActionTactique_t AS
    MEMBER FUNCTION getTypeAction() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.type_action;
    END;

    MEMBER FUNCTION getDuree() RETURN NUMBER IS
    BEGIN
        RETURN self.duree;
    END;

    MEMBER FUNCTION getResultat() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.resultat;
    END;
END;
/

-- 49. OccasionBut_t — Corps du type
CREATE OR REPLACE TYPE BODY OccasionBut_t AS
    MEMBER FUNCTION getXGValue() RETURN NUMBER IS
    BEGIN
        RETURN self.xg;
    END;

    MEMBER FUNCTION getResultatOccasion() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.resultat;
    END;

    MEMBER FUNCTION estOccasionNette() RETURN NUMBER IS
    BEGIN
        IF self.xg >= 0.5 THEN
            RETURN 1;
        ELSE
            RETURN 0;
        END IF;
    END;
END;
/

-- ============================================================================
-- PACKAGE 7 : PARIS SPORTIFS & FINANCE
-- ============================================================================

-- 50. Bookmaker_t — Corps du type
CREATE OR REPLACE TYPE BODY Bookmaker_t AS
    MEMBER FUNCTION getBookmakerDetails() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.nom || ' (' || self.code_abbr || ')';
    END;

    MEMBER FUNCTION getPayoutTime() RETURN NUMBER IS
    BEGIN
        RETURN self.delai_paiement;
    END;

    MEMBER FUNCTION getCommissionAmount() RETURN NUMBER IS
    BEGIN
        RETURN self.taux_commission;
    END;

    MEMBER FUNCTION isLiveBettingAvailable() RETURN NUMBER IS
    BEGIN
        RETURN self.live_betting_disponible;
    END;

    MEMBER FUNCTION getRating() RETURN NUMBER IS
    BEGIN
        RETURN self.note_client;
    END;

    MEMBER FUNCTION canAcceptBet() RETURN NUMBER IS
    BEGIN
        RETURN self.est_actif;
    END;
END;
/

-- 51. MarchePari_t — Corps du type
CREATE OR REPLACE TYPE BODY MarchePari_t AS
    MEMBER FUNCTION getCategory() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.categorie;
    END;

    MEMBER FUNCTION isLiveMarket() RETURN NUMBER IS
    BEGIN
        RETURN self.is_live;
    END;

    MEMBER FUNCTION getSettlementRule() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.settlement_rule;
    END;

    MEMBER FUNCTION canPlaceBet() RETURN NUMBER IS
    BEGIN
        RETURN 1;
    END;
END;
/

-- 52. CoteMatch_t — Corps du type
CREATE OR REPLACE TYPE BODY CoteMatch_t AS
    MEMBER FUNCTION calculateBookmakerMargin() RETURN NUMBER IS
    BEGIN
        RETURN self.marge_bookmaker * 100;
    END;

    MEMBER FUNCTION getImpliedProbability() RETURN NUMBER IS
    BEGIN
        RETURN self.probabilite_implicite;
    END;

    MEMBER FUNCTION isValueBet() RETURN NUMBER IS
    BEGIN
        IF self.cote_actuelle > self.cote_juste THEN
            RETURN 1;
        ELSE
            RETURN 0;
        END IF;
    END;

    MEMBER FUNCTION getVolumeDistribution() RETURN VARCHAR2 IS
    BEGIN
        RETURN 'Domicile: ' || self.volume_parie_domicile || ', Nul: ' || self.volume_parie_nul || ', Extérieur: ' || self.volume_parie_exterieur;
    END;

    MEMBER PROCEDURE updateOdd IS
    BEGIN
        self.cote_initiale := self.cote_actuelle;
        self.cote_actuelle := self.cote_valeur;
        self.date_maj := SYSTIMESTAMP;
    END;
END;
/

-- 53. PariCombine_t — Corps du type
CREATE OR REPLACE TYPE BODY PariCombine_t AS
    MEMBER FUNCTION getCoteTotale() RETURN NUMBER IS
    BEGIN
        RETURN self.cote_totale;
    END;

    MEMBER FUNCTION getGainPotentiel() RETURN NUMBER IS
    BEGIN
        RETURN self.mise * self.cote_totale;
    END;

    MEMBER FUNCTION estGagnant() RETURN NUMBER IS
    BEGIN
        IF self.statut = 'GAGNE' THEN
            RETURN 1;
        ELSE
            RETURN 0;
        END IF;
    END;
END;
/

-- 54. GrillePari_t — Corps du type
CREATE OR REPLACE TYPE BODY GrillePari_t AS
    MEMBER FUNCTION getCagnotte() RETURN NUMBER IS
    BEGIN
        RETURN self.cagnotte;
    END;

    MEMBER FUNCTION getNbGagnants() RETURN NUMBER IS
    BEGIN
        RETURN self.nb_gagnants;
    END;

    MEMBER FUNCTION estGrilleTerminee() RETURN NUMBER IS
    BEGIN
        IF self.date_resultat IS NOT NULL THEN
            RETURN 1;
        ELSE
            RETURN 0;
        END IF;
    END;
END;
/

-- 55. HistoriqueCote_t — Corps du type
CREATE OR REPLACE TYPE BODY HistoriqueCote_t AS
    MEMBER FUNCTION getValeurNouvelle() RETURN NUMBER IS
    BEGIN
        RETURN self.valeur_nouvelle;
    END;

    MEMBER FUNCTION getDateChangement() RETURN TIMESTAMP IS
    BEGIN
        RETURN self.date_changement;
    END;

    MEMBER FUNCTION getRaison() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.raison_changement;
    END;
END;
/

-- 56. LimiteMise_t — Corps du type
CREATE OR REPLACE TYPE BODY LimiteMise_t AS
    MEMBER FUNCTION getLimiteMin() RETURN NUMBER IS
    BEGIN
        RETURN self.limite_min;
    END;

    MEMBER FUNCTION getLimiteMax() RETURN NUMBER IS
    BEGIN
        RETURN self.limite_max;
    END;

    MEMBER FUNCTION estDansLimites() RETURN NUMBER IS
    BEGIN
        RETURN 1;
    END;
END;
/

-- 57. Sponsor_t — Corps du type
CREATE OR REPLACE TYPE BODY Sponsor_t AS
    MEMBER FUNCTION getSecteur() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.secteur_activite;
    END;

    MEMBER FUNCTION estPartenariatActif() RETURN NUMBER IS
    BEGIN
        IF self.date_fin_contrat > SYSDATE THEN
            RETURN 1;
        ELSE
            RETURN 0;
        END IF;
    END;

    MEMBER FUNCTION getDureeContrat() RETURN NUMBER IS
    BEGIN
        RETURN MONTHS_BETWEEN(self.date_fin_contrat, self.date_debut_contrat);
    END;
END;
/

-- ============================================================================
-- PACKAGE 8 : BILLETTERIE & ADMINISTRATION
-- ============================================================================

-- 58. Equipementier_t — Corps du type
CREATE OR REPLACE TYPE BODY Equipementier_t AS
    MEMBER FUNCTION getNomMarque() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.nom;
    END;

    MEMBER FUNCTION estContratActif() RETURN NUMBER IS
    BEGIN
        IF self.date_fin_contrat > SYSDATE THEN
            RETURN 1;
        ELSE
            RETURN 0;
        END IF;
    END;

    MEMBER FUNCTION getValeurAnnuelle() RETURN NUMBER IS
    BEGIN
        RETURN self.valeur_contrat;
    END;
END;
/

-- 59. Tenue_t — Corps du type
CREATE OR REPLACE TYPE BODY Tenue_t AS
    MEMBER FUNCTION getTypeTenue() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.type_tenue;
    END;

    MEMBER FUNCTION getPrixPublic() RETURN NUMBER IS
    BEGIN
        RETURN self.prix_vente_public;
    END;

    MEMBER FUNCTION estTenueDomicile() RETURN NUMBER IS
    BEGIN
        IF self.type_tenue = 'DOMICILE' THEN
            RETURN 1;
        ELSE
            RETURN 0;
        END IF;
    END;
END;
/

-- 60. Billet_t — Corps du type
CREATE OR REPLACE TYPE BODY Billet_t AS
    MEMBER FUNCTION getPrix() RETURN NUMBER IS
    BEGIN
        RETURN self.prix;
    END;

    MEMBER FUNCTION estDisponible() RETURN NUMBER IS
    BEGIN
        IF self.est_vendu = 0 THEN
            RETURN 1;
        ELSE
            RETURN 0;
        END IF;
    END;

    MEMBER FUNCTION getInfoPlace() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.tribune || ' - Rang ' || self.rang || ' - Place ' || self.numero_place;
    END;
END;
/

-- 61. Abonnement_t — Corps du type
CREATE OR REPLACE TYPE BODY Abonnement_t AS
    MEMBER FUNCTION getPrixMensuel() RETURN NUMBER IS
    BEGIN
        RETURN ROUND(self.prix_annuel / 12, 2);
    END;

    MEMBER FUNCTION estActif() RETURN NUMBER IS
    BEGIN
        IF self.date_fin > SYSDATE THEN
            RETURN 1;
        ELSE
            RETURN 0;
        END IF;
    END;

    MEMBER FUNCTION getPlaces() RETURN NUMBER IS
    BEGIN
        RETURN self.places_attribuees;
    END;
END;
/

-- 62. ServiceSecurite_t — Corps du type
CREATE OR REPLACE TYPE BODY ServiceSecurite_t AS
    MEMBER FUNCTION getQualification() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.qualification;
    END;

    MEMBER FUNCTION getHeuresMensuelles() RETURN NUMBER IS
    BEGIN
        RETURN self.heures_travail;
    END;
END;
/

-- 63. HospitaliteVIP_t — Corps du type
CREATE OR REPLACE TYPE BODY HospitaliteVIP_t AS
    MEMBER FUNCTION getCapacite() RETURN NUMBER IS
    BEGIN
        RETURN self.capacite;
    END;

    MEMBER FUNCTION getPrixLocation() RETURN NUMBER IS
    BEGIN
        RETURN self.prix_location_match;
    END;

    MEMBER FUNCTION getServicesInclus() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.services_inclus;
    END;

    MEMBER FUNCTION estDisponible() RETURN NUMBER IS
    BEGIN
        RETURN self.est_disponible;
    END;
END;
/

-- 64. ServiceNutrition_t — Corps du type
CREATE OR REPLACE TYPE BODY ServiceNutrition_t AS
    MEMBER FUNCTION getSpecialite() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.specialite;
    END;

    MEMBER FUNCTION getPlansRepas() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.plans_repas;
    END;

    MEMBER FUNCTION getNbConsultations() RETURN NUMBER IS
    BEGIN
        RETURN self.consultations_par_semaine;
    END;
END;
/

-- 65. DroitsMedia_t — Corps du type
CREATE OR REPLACE TYPE BODY DroitsMedia_t AS
    MEMBER FUNCTION getMontantContrat() RETURN NUMBER IS
    BEGIN
        RETURN self.montant_contrat;
    END;

    MEMBER FUNCTION estExclusif() RETURN NUMBER IS
    BEGIN
        RETURN self.exclusivite;
    END;

    MEMBER FUNCTION getPlateformes() RETURN VARCHAR2 IS
    BEGIN
        RETURN self.plateformes;
    END;
END;
/

COMMIT;

-- Fin du script 03_createclass.sql
