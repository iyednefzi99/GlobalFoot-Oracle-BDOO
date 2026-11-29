-- ============================================================================
-- SCRIPT : Spécifications des types objets + Tables objets + Contraintes REF
-- Projet : GlobalFoot (Oracle Objet-relationnel / SQL3)
-- Critère : Types de classes et sous-classes, REF, tables et contraintes
-- Conformité : 100% aligné avec les diagrammes PlantUML des 8 packages
-- ============================================================================

SET SERVEROUTPUT ON;

-- ============================================================================
-- COLLECTIONS IMBRIQUEES
-- ============================================================================

CREATE OR REPLACE TYPE jersey_info_t AS OBJECT (
    saison         VARCHAR2(20),
    numero_maillot NUMBER,
    equipe_nom     VARCHAR2(100)
);
/

CREATE OR REPLACE TYPE jersey_history_tab_t IS TABLE OF jersey_info_t;
/

-- ============================================================================
-- PACKAGE 1 : GOUVERNANCE & INSTITUTIONS
-- ============================================================================

-- 1. EntiteGouvernance_t (Abstraite)
CREATE OR REPLACE TYPE EntiteGouvernance_t AS OBJECT (
    entite_id       NUMBER,
    nom             VARCHAR2(150),
    siege           VARCHAR2(200),
    annee_fondation NUMBER(4),
    president       VARCHAR2(100),
    site_web        VARCHAR2(200),
    budget_annuel   NUMBER(12,2),
    est_actif       NUMBER(1),
    NOT INSTANTIABLE MEMBER FUNCTION getDetails() RETURN VARCHAR2,
    NOT INSTANTIABLE MEMBER FUNCTION getRoleGouvernance() RETURN VARCHAR2
) NOT INSTANTIABLE NOT FINAL;
/

-- 2. Confederation_t
CREATE OR REPLACE TYPE Confederation_t UNDER EntiteGouvernance_t (
    confed_id                NUMBER,
    code_abbr                VARCHAR2(15),
    region                   VARCHAR2(100),
    annee_fondation_conf     NUMBER(4),
    ville_siege              VARCHAR2(100),
    nb_associations_membres  NUMBER,
    competition_phare        VARCHAR2(100),
    coefficient_uefa         NUMBER(5,2),
    OVERRIDING MEMBER FUNCTION getDetails() RETURN VARCHAR2,
    MEMBER FUNCTION estAffilieeFIFA() RETURN NUMBER,
    MEMBER FUNCTION getNbAssociations() RETURN NUMBER,
    MEMBER FUNCTION getContinent() RETURN VARCHAR2
) NOT FINAL;
/

-- 3. AssociationNationale_t
CREATE OR REPLACE TYPE AssociationNationale_t UNDER EntiteGouvernance_t (
    assoc_id                   NUMBER,
    code_fifa                  VARCHAR2(3),
    pays                       VARCHAR2(100),
    confederation_ref          REF Confederation_t,
    presidente                 VARCHAR2(100),
    annee_affiliation_fifa     NUMBER(4),
    nb_clubs_affilies          NUMBER,
    stade_national             VARCHAR2(150),
    classement_fifa            NUMBER,
    budget_federation          NUMBER(12,2),
    OVERRIDING MEMBER FUNCTION getDetails() RETURN VARCHAR2,
    MEMBER FUNCTION getClassementFIFA() RETURN NUMBER,
    MEMBER FUNCTION getNbClubs() RETURN NUMBER,
    MEMBER FUNCTION getNom() RETURN VARCHAR2
) NOT FINAL;
/

-- 4. Ville_t
CREATE OR REPLACE TYPE Ville_t AS OBJECT (
    ville_id           NUMBER,
    nom                VARCHAR2(100),
    pays_ref           REF AssociationNationale_t,
    code_postal        VARCHAR2(20),
    population         NUMBER,
    fuseau_horaire     VARCHAR2(50),
    est_capitale       NUMBER(1),
    aeroport_international VARCHAR2(150),
    MEMBER FUNCTION getNomComplet() RETURN VARCHAR2,
    MEMBER FUNCTION estGrandeVille() RETURN NUMBER
);
/

-- 5. Ligue_t
CREATE OR REPLACE TYPE Ligue_t UNDER EntiteGouvernance_t (
    ligue_id             NUMBER,
    code_division        VARCHAR2(20),
    nom_ligue            VARCHAR2(100),
    niveau               NUMBER,
    nb_equipes           NUMBER,
    format_competition   VARCHAR2(50),
    sponsor_titre        VARCHAR2(200),
    droits_tv_valeur     NUMBER(12,2),
    saison_active        VARCHAR2(20),
    association_ref      REF AssociationNationale_t,
    OVERRIDING MEMBER FUNCTION getDetails() RETURN VARCHAR2,
    MEMBER FUNCTION getSystemePoints() RETURN VARCHAR2,
    MEMBER FUNCTION getEquipes() RETURN VARCHAR2,
    MEMBER FUNCTION estSaisonActive() RETURN NUMBER
) NOT FINAL;
/

-- 6. CommissionDiscipline_t
CREATE OR REPLACE TYPE CommissionDiscipline_t UNDER EntiteGouvernance_t (
    commission_id     NUMBER,
    nb_membres        NUMBER,
    types_sanctions   VARCHAR2(500),
    frequence_reunion VARCHAR2(50),
    association_ref   REF AssociationNationale_t,
    OVERRIDING MEMBER FUNCTION getDetails() RETURN VARCHAR2,
    MEMBER FUNCTION getSanctions() RETURN VARCHAR2,
    MEMBER FUNCTION estActive() RETURN NUMBER,
    MEMBER FUNCTION getNbMembres() RETURN NUMBER
) NOT FINAL;
/

-- 7. CommissionArbitrage_t
CREATE OR REPLACE TYPE CommissionArbitrage_t UNDER EntiteGouvernance_t (
    commission_id           NUMBER,
    nb_arbitres_enregistres NUMBER,
    niveaux_arbitres        VARCHAR2(200),
    formation_obligatoire   NUMBER(1),
    evaluation_mensuelle    NUMBER(1),
    association_ref         REF AssociationNationale_t,
    OVERRIDING MEMBER FUNCTION getDetails() RETURN VARCHAR2,
    MEMBER FUNCTION getNiveaux() RETURN VARCHAR2,
    MEMBER FUNCTION estActive() RETURN NUMBER,
    MEMBER FUNCTION getNbArbitres() RETURN NUMBER
) NOT FINAL;
/

-- 8. OrganeAntidopage_t
CREATE OR REPLACE TYPE OrganeAntidopage_t UNDER EntiteGouvernance_t (
    organe_id             NUMBER,
    laboratoire_partenaire VARCHAR2(150),
    agrement_ama          DATE,
    nb_controles_annee    NUMBER,
    substances_interdites VARCHAR2(1000),
    association_ref       REF AssociationNationale_t,
    OVERRIDING MEMBER FUNCTION getDetails() RETURN VARCHAR2,
    MEMBER FUNCTION getSubstancesInterdites() RETURN VARCHAR2,
    MEMBER FUNCTION getNbControles() RETURN NUMBER,
    MEMBER FUNCTION estAgreeAMA() RETURN NUMBER
) NOT FINAL;
/

-- 9. LigueContinentale_t
CREATE OR REPLACE TYPE LigueContinentale_t UNDER EntiteGouvernance_t (
    ligue_id                   NUMBER,
    nom_ligue_continentale     VARCHAR2(150),
    annee_creation             NUMBER(4),
    nb_equipes_participantes   NUMBER,
    format_competition_cont    VARCHAR2(50),
    droits_tv_valeur_cont      NUMBER(12,2),
    prime_vainqueur            NUMBER(12,2),
    confederation_ref          REF Confederation_t,
    OVERRIDING MEMBER FUNCTION getDetails() RETURN VARCHAR2,
    MEMBER FUNCTION getFormat() RETURN VARCHAR2,
    MEMBER FUNCTION getPrimeVainqueur() RETURN NUMBER,
    MEMBER FUNCTION estActive() RETURN NUMBER
) NOT FINAL;
/

-- ============================================================================
-- PACKAGE 2 : INFRASTRUCTURES & EQUIPEMENTS
-- ============================================================================

-- 10. InstallationSportive_t (Abstraite)
CREATE OR REPLACE TYPE InstallationSportive_t AS OBJECT (
    installation_id     NUMBER,
    nom                 VARCHAR2(150),
    capacite            NUMBER,
    ville_ref           REF Ville_t,
    adresse             VARCHAR2(255),
    date_inauguration   DATE,
    proprietaire        VARCHAR2(150),
    categorie_securite  VARCHAR2(20),
    eclairage_lux       NUMBER,
    annee_renovation    NUMBER(4),
    coordonnees_gps     VARCHAR2(100),
    NOT INSTANTIABLE MEMBER FUNCTION getDetails() RETURN VARCHAR2,
    NOT INSTANTIABLE MEMBER FUNCTION getTypeInstallation() RETURN VARCHAR2,
    NOT INSTANTIABLE MEMBER FUNCTION respecteStandardsInternationaux() RETURN NUMBER
) NOT INSTANTIABLE NOT FINAL;
/

-- 11. Stade_t
CREATE OR REPLACE TYPE Stade_t UNDER InstallationSportive_t (
    type_pelouse       VARCHAR2(50),
    nom_commercial     VARCHAR2(150),
    chauffage          NUMBER(1),
    positions_media    NUMBER,
    loges_vip          NUMBER,
    places_hospitalite NUMBER,
    places_pmr         NUMBER,
    parking            NUMBER,
    musee_club         NUMBER(1),
    boutique_club      NUMBER(1),
    club_domicile_ref  REF Club_t,
    OVERRIDING MEMBER FUNCTION getDetails() RETURN VARCHAR2,
    MEMBER FUNCTION getNomCommercial() RETURN VARCHAR2,
    MEMBER FUNCTION getCapaciteDisponible() RETURN NUMBER,
    MEMBER FUNCTION estPretPourTV() RETURN NUMBER,
    OVERRIDING MEMBER FUNCTION getTypeInstallation() RETURN VARCHAR2
) NOT FINAL;
/

-- 12. CentreEntrainement_t
CREATE OR REPLACE TYPE CentreEntrainement_t UNDER InstallationSportive_t (
    centre_id             NUMBER,
    club_ref              REF Club_t,
    nb_terrains           NUMBER,
    gymnase               NUMBER(1),
    piscine_reeducation   NUMBER(1),
    salle_reunion_tactique NUMBER(1),
    logement_joueurs      NUMBER(1),
    directeur_technique   VARCHAR2(100),
    OVERRIDING MEMBER FUNCTION getDetails() RETURN VARCHAR2,
    MEMBER FUNCTION getCapacite() RETURN NUMBER,
    MEMBER FUNCTION getNbTerrains() RETURN NUMBER,
    MEMBER FUNCTION estEquipeReserve() RETURN NUMBER,
    MEMBER FUNCTION getDirecteurTechnique() RETURN VARCHAR2,
    OVERRIDING MEMBER FUNCTION getTypeInstallation() RETURN VARCHAR2
) NOT FINAL;
/

-- 13. AcademieJeunesse_t
CREATE OR REPLACE TYPE AcademieJeunesse_t UNDER InstallationSportive_t (
    academie_id         NUMBER,
    club_ref            REF Club_t,
    capacite_hebergement NUMBER,
    label_federation    VARCHAR2(100),
    directeur_ref       REF StaffMedical_t,
    nb_joueurs_formes   NUMBER,
    taux_reussite       NUMBER(5,2),
    OVERRIDING MEMBER FUNCTION getDetails() RETURN VARCHAR2,
    MEMBER FUNCTION getCapacite() RETURN NUMBER,
    MEMBER FUNCTION estLabellise() RETURN NUMBER,
    MEMBER FUNCTION getNbJoueursFormes() RETURN NUMBER,
    MEMBER FUNCTION getTauxReussite() RETURN NUMBER,
    OVERRIDING MEMBER FUNCTION getTypeInstallation() RETURN VARCHAR2
) NOT FINAL;
/

-- 14. SalleReeducation_t
CREATE OR REPLACE TYPE SalleReeducation_t UNDER InstallationSportive_t (
    salle_id             NUMBER,
    club_ref             REF Club_t,
    equipements          VARCHAR2(500),
    capacite_quotidienne NUMBER,
    medecin_responsable_ref REF StaffMedical_t,
    specialites          VARCHAR2(300),
    est_actif            NUMBER(1),
    OVERRIDING MEMBER FUNCTION getDetails() RETURN VARCHAR2,
    MEMBER FUNCTION getEquipements() RETURN VARCHAR2,
    MEMBER FUNCTION getCapaciteQuotidienne() RETURN NUMBER,
    MEMBER FUNCTION getMedecinResponsable() RETURN VARCHAR2,
    OVERRIDING MEMBER FUNCTION getTypeInstallation() RETURN VARCHAR2
) NOT FINAL;
/

-- 15. BoutiqueOfficielle_t
CREATE OR REPLACE TYPE BoutiqueOfficielle_t UNDER InstallationSportive_t (
    boutique_id    NUMBER,
    club_ref       REF Club_t,
    site_web       VARCHAR2(200),
    date_ouverture DATE,
    ca_annuel      NUMBER(12,2),
    nb_employes    NUMBER,
    produits_phares VARCHAR2(500),
    OVERRIDING MEMBER FUNCTION getDetails() RETURN VARCHAR2,
    MEMBER FUNCTION getCAAnnuel() RETURN NUMBER,
    MEMBER FUNCTION getProduitsPhares() RETURN VARCHAR2,
    MEMBER FUNCTION estBoutiquePhysique() RETURN NUMBER,
    OVERRIDING MEMBER FUNCTION getTypeInstallation() RETURN VARCHAR2
) NOT FINAL;
/

-- 16. MuseeClub_t
CREATE OR REPLACE TYPE MuseeClub_t UNDER InstallationSportive_t (
    musee_id             NUMBER,
    club_ref             REF Club_t,
    date_ouverture       DATE,
    nb_trophees_exposes  NUMBER,
    capacite_visiteurs   NUMBER,
    prix_entree          NUMBER(6,2),
    visites_annuelles    NUMBER,
    OVERRIDING MEMBER FUNCTION getDetails() RETURN VARCHAR2,
    MEMBER FUNCTION getNbTrophees() RETURN NUMBER,
    MEMBER FUNCTION getPrixEntree() RETURN NUMBER,
    MEMBER FUNCTION getVisitesAnnuelles() RETURN NUMBER,
    OVERRIDING MEMBER FUNCTION getTypeInstallation() RETURN VARCHAR2
) NOT FINAL;
/

-- 17. ZoneVIP_t
CREATE OR REPLACE TYPE ZoneVIP_t UNDER InstallationSportive_t (
    zone_id               NUMBER,
    stade_ref             REF Stade_t,
    capacite              NUMBER,
    type_zone             VARCHAR2(50),
    prix_location_match   NUMBER(10,2),
    services_inclus       VARCHAR2(500),
    est_disponible        NUMBER(1),
    OVERRIDING MEMBER FUNCTION getDetails() RETURN VARCHAR2,
    MEMBER FUNCTION getCapacite() RETURN NUMBER,
    MEMBER FUNCTION getPrixLocation() RETURN NUMBER,
    MEMBER FUNCTION getServicesInclus() RETURN VARCHAR2,
    MEMBER FUNCTION estDisponible() RETURN NUMBER,
    OVERRIDING MEMBER FUNCTION getTypeInstallation() RETURN VARCHAR2
) NOT FINAL;
/

-- ============================================================================
-- PACKAGE 3 : PERSONNES & METIERS
-- ============================================================================

-- 18. Personne_t (Abstraite)
CREATE OR REPLACE TYPE Personne_t AS OBJECT (
    personne_id          NUMBER,
    prenom               VARCHAR2(80),
    nom                  VARCHAR2(80),
    date_naissance       DATE,
    nationalite_ref      REF AssociationNationale_t,
    fifa_id              VARCHAR2(50),
    licence_nationale    VARCHAR2(50),
    langues              VARCHAR2(500),
    telephone_urgence     VARCHAR2(20),
    nom_agent            VARCHAR2(100),
    telephone_agent      VARCHAR2(20),
    salaire_annuel       NUMBER(10,2),
    numero_passeport     VARCHAR2(20),
    statut_visa          VARCHAR2(50),
    certificat_medical   NUMBER(1),
    groupe_sanguin       VARCHAR2(5),
    est_capitaine        NUMBER(1),
    jersey_history       jersey_history_tab_t,
    NOT INSTANTIABLE MEMBER FUNCTION getDescriptionRole() RETURN VARCHAR2,
    NOT INSTANTIABLE MEMBER FUNCTION calculerAge() RETURN NUMBER,
    NOT INSTANTIABLE ORDER MEMBER FUNCTION compareExperience(p_other Personne_t) RETURN INTEGER,
    MEMBER FUNCTION getLangues() RETURN VARCHAR2,
    MEMBER FUNCTION estEligibleToPlay() RETURN NUMBER,
    MEMBER FUNCTION getAgentContact() RETURN VARCHAR2,
    MEMBER FUNCTION hasValidVisa() RETURN NUMBER,
    MEMBER FUNCTION getFullName() RETURN VARCHAR2
) NOT INSTANTIABLE NOT FINAL;
/

-- 19. Joueur_t
CREATE OR REPLACE TYPE Joueur_t UNDER Personne_t (
    maillot_club             NUMBER(2),
    maillot_selection        NUMBER(2),
    taille                   NUMBER(5,2),
    poids                    NUMBER(5,2),
    pied_prefere             VARCHAR2(10),
    club_employeur_ref       REF Club_t,
    selection_nationale_ref  REF EquipeNationale_t,
    date_fin_contrat         DATE,
    clause_liberatoire       NUMBER(12,2),
    valeur_marchande         NUMBER(12,2),
    poste_principal_ref      REF Poste_t,
    poste_secondaire_ref     REF Poste_t,
    historique_blessures     VARCHAR2(1000),
    dernier_controle_medical DATE,
    buts_carriere            NUMBER,
    passes_carriere          NUMBER,
    jaunes_carriere          NUMBER,
    rouges_carriere          NUMBER,
    selections               NUMBER,
    buts_selection           NUMBER,
    droits_image             NUMBER(1),
    dernier_test_dopage      DATE,
    resultat_dopage            VARCHAR2(50),
    OVERRIDING MEMBER FUNCTION getDescriptionRole() RETURN VARCHAR2,
    MEMBER FUNCTION calculerIMC() RETURN NUMBER,
    MEMBER FUNCTION getValeurMarchande() RETURN NUMBER,
    MEMBER FUNCTION getStatutContrat() RETURN VARCHAR2,
    MEMBER FUNCTION getRisqueBlessure() RETURN VARCHAR2,
    MEMBER FUNCTION estBlesse() RETURN NUMBER,
    OVERRIDING MEMBER FUNCTION compareExperience(p_other Personne_t) RETURN INTEGER
) NOT FINAL;
/

-- Collection de références joueurs (doit être après Joueur_t)
CREATE OR REPLACE TYPE joueur_ref_tab_t IS TABLE OF REF Joueur_t;
/

-- 20. Entraineur_t
CREATE OR REPLACE TYPE Entraineur_t UNDER Personne_t (
    licence_entrainement VARCHAR2(50),
    specialisation       VARCHAR2(80),
    niveau_licence       VARCHAR2(20),
    style_jeu            VARCHAR2(50),
    formation_preferee   VARCHAR2(20),
    date_fin_contrat     DATE,
    clause_renvoi        NUMBER(12,2),
    clubs_precedents     VARCHAR2(500),
    trophees_gagnes      NUMBER,
    matchs_geres         NUMBER,
    victoires            NUMBER,
    nuls                 NUMBER,
    defaites             NUMBER,
    pourcentage_victoires NUMBER(5,2),
    taille_staff         NUMBER,
    conferences_presse   NUMBER,
    OVERRIDING MEMBER FUNCTION getDescriptionRole() RETURN VARCHAR2,
    MEMBER FUNCTION getFormationTactique() RETURN VARCHAR2,
    MEMBER FUNCTION getPourcentageVictoires() RETURN NUMBER,
    MEMBER FUNCTION getResumeCarriere() RETURN VARCHAR2,
    MEMBER FUNCTION estRenvoie() RETURN NUMBER,
    MEMBER FUNCTION selectionnerOnzeDepart() RETURN VARCHAR2,
    OVERRIDING MEMBER FUNCTION compareExperience(p_other Personne_t) RETURN INTEGER
) NOT FINAL;
/

-- 21. Arbitre_t
CREATE OR REPLACE TYPE Arbitre_t UNDER Personne_t (
    niveau_arbitre     VARCHAR2(50),
    annee_badge_fifa   NUMBER(4),
    categorie          VARCHAR2(30),
    badge_fifa         NUMBER(1),
    matchs_officier    NUMBER,
    jaunes_donnes      NUMBER,
    rouges_donnes      NUMBER,
    penalty_accordes   NUMBER,
    niveau_forme       VARCHAR2(20),
    age_retraite       NUMBER,
    annees_experience  NUMBER,
    var_certifie       NUMBER(1),
    assistant_certifie NUMBER(1),
    matchs_saison      NUMBER,
    OVERRIDING MEMBER FUNCTION getDescriptionRole() RETURN VARCHAR2,
    MEMBER FUNCTION getNiveauArbitre() RETURN VARCHAR2,
    MEMBER FUNCTION estTitulairesBadgeFIFA() RETURN NUMBER,
    MEMBER FUNCTION getCartonsParMatch() RETURN NUMBER,
    MEMBER FUNCTION peutOfficierInternational() RETURN NUMBER,
    MEMBER FUNCTION estRetraite() RETURN NUMBER,
    OVERRIDING MEMBER FUNCTION compareExperience(p_other Personne_t) RETURN INTEGER
) NOT FINAL;
/

-- 22. AssistantArbitrage_t
CREATE OR REPLACE TYPE AssistantArbitrage_t UNDER Personne_t (
    role_assistant     VARCHAR2(50),
    categorie          VARCHAR2(30),
    badge_fifa         NUMBER(1),
    matchs_officier    NUMBER,
    hors_jeu_signales  NUMBER,
    niveau_forme       VARCHAR2(20),
    age_retraite       NUMBER,
    annees_experience  NUMBER,
    var_certifie       NUMBER(1),
    peut_etre_arbitre  NUMBER(1),
    matchs_saison      NUMBER,
    OVERRIDING MEMBER FUNCTION getDescriptionRole() RETURN VARCHAR2,
    MEMBER FUNCTION getHorsJeuParMatch() RETURN NUMBER,
    MEMBER FUNCTION peutOfficierInternational() RETURN NUMBER,
    MEMBER FUNCTION estRetraite() RETURN NUMBER,
    MEMBER FUNCTION promouvoirVersArbitre() RETURN VARCHAR2,
    OVERRIDING MEMBER FUNCTION compareExperience(p_other Personne_t) RETURN INTEGER
) NOT FINAL;
/

-- 23. StaffMedical_t
CREATE OR REPLACE TYPE StaffMedical_t UNDER Personne_t (
    specialite             VARCHAR2(100),
    diplome                VARCHAR2(100),
    date_embauche          DATE,
    salaire_mensuel        NUMBER(10,2),
    club_ref               REF Club_t,
    diplome_sport_medecine NUMBER(1),
    OVERRIDING MEMBER FUNCTION getDescriptionRole() RETURN VARCHAR2,
    MEMBER FUNCTION getSpecialite() RETURN VARCHAR2,
    MEMBER FUNCTION getSalaireAnnuel() RETURN NUMBER,
    MEMBER FUNCTION estDisponible() RETURN NUMBER,
    OVERRIDING MEMBER FUNCTION compareExperience(p_other Personne_t) RETURN INTEGER
) NOT FINAL;
/

-- 24. Recruteur_t
CREATE OR REPLACE TYPE Recruteur_t UNDER Personne_t (
    zone_geographique VARCHAR2(200),
    club_ref          REF Club_t,
    date_embauche     DATE,
    joueurs_recommandes NUMBER,
    taux_reussite     NUMBER(5,2),
    reseau_contacts   VARCHAR2(500),
    OVERRIDING MEMBER FUNCTION getDescriptionRole() RETURN VARCHAR2,
    MEMBER FUNCTION getZoneSpecialite() RETURN VARCHAR2,
    MEMBER FUNCTION getTauxReussite() RETURN NUMBER,
    OVERRIDING MEMBER FUNCTION compareExperience(p_other Personne_t) RETURN INTEGER
) NOT FINAL;
/

-- 25. Dirigeant_t
CREATE OR REPLACE TYPE Dirigeant_t UNDER Personne_t (
    fonction            VARCHAR2(100),
    club_ref            REF Club_t,
    date_debut_mandat   DATE,
    date_fin_mandat     DATE,
    mode_designation    VARCHAR2(100),
    experience_annees   NUMBER,
    OVERRIDING MEMBER FUNCTION getDescriptionRole() RETURN VARCHAR2,
    MEMBER FUNCTION getFonction() RETURN VARCHAR2,
    MEMBER FUNCTION estMandatActif() RETURN NUMBER,
    MEMBER FUNCTION getDureeMandat() RETURN NUMBER,
    OVERRIDING MEMBER FUNCTION compareExperience(p_other Personne_t) RETURN INTEGER
) NOT FINAL;
/

-- ============================================================================
-- PACKAGE 4 : EQUIPES & EFFECTIFS
-- ============================================================================

-- 26. Equipe_t (Abstraite)
CREATE OR REPLACE TYPE Equipe_t AS OBJECT (
    equipe_id      NUMBER,
    nom            VARCHAR2(100),
    nom_court      VARCHAR2(20),
    pays_ref       REF AssociationNationale_t,
    annee_fondation NUMBER(4),
    couleurs       VARCHAR2(100),
    surnom         VARCHAR2(100),
    site_web       VARCHAR2(200),
    budget         NUMBER(12,2),
    presidente     VARCHAR2(100),
    ligue_ref      REF Competition_t,
    classement     NUMBER,
    logo_url       VARCHAR2(500),
    est_professionnel NUMBER(1),
    NOT INSTANTIABLE MEMBER FUNCTION getCategorieEquipe() RETURN VARCHAR2,
    NOT INSTANTIABLE MEMBER FUNCTION getCouleurs() RETURN VARCHAR2,
    NOT INSTANTIABLE MEMBER FUNCTION getLigueActuelle() RETURN VARCHAR2,
    NOT INSTANTIABLE MEMBER FUNCTION getBudget() RETURN NUMBER,
    NOT INSTANTIABLE MEMBER FUNCTION estProfessionnel() RETURN NUMBER,
    MEMBER FUNCTION getAgeEquipe() RETURN NUMBER,
    MEMBER FUNCTION mettreAJourClassement() RETURN VARCHAR2,
    MEMBER FUNCTION getResumeEquipe() RETURN VARCHAR2
) NOT INSTANTIABLE NOT FINAL;
/

-- Collection de références équipes (doit être après Equipe_t)
CREATE OR REPLACE TYPE equipe_ref_tab_t IS TABLE OF REF Equipe_t;
/

-- 27. Club_t
CREATE OR REPLACE TYPE Club_t UNDER Equipe_t (
    stade_domicile_ref     REF Stade_t,
    division_actuelle      VARCHAR2(50),
    classement_club        NUMBER,
    centre_formation       VARCHAR2(150),
    directeur_academie     VARCHAR2(100),
    valeur_droits_tv       NUMBER(12,2),
    nb_supporters          NUMBER,
    a_equipe_feminine      NUMBER(1),
    a_equipe_reserve       NUMBER(1),
    date_creation_officielle DATE,
    OVERRIDING MEMBER FUNCTION getCategorieEquipe() RETURN VARCHAR2,
    MEMBER FUNCTION getDivisionActuelle() RETURN VARCHAR2,
    MEMBER FUNCTION getBudgetClub() RETURN NUMBER,
    MEMBER FUNCTION getNbSupporters() RETURN NUMBER,
    MEMBER FUNCTION aCentreFormation() RETURN NUMBER,
    MEMBER FUNCTION mettreAJourClassementClub() RETURN VARCHAR2,
    MEMBER FUNCTION getSponsors() RETURN VARCHAR2
) NOT FINAL;
/

-- 28. EquipeNationale_t
CREATE OR REPLACE TYPE EquipeNationale_t UNDER Equipe_t (
    code_fifa                    VARCHAR2(10),
    classement_fifa              NUMBER,
    confederation_ref            REF Confederation_t,
    entraineur_ref               REF Entraineur_t,
    titres_coupe_monde           NUMBER,
    titres_continentaux          NUMBER,
    participations_cdm           NUMBER,
    participations_continentales NUMBER,
    stade_domicile_ref           REF Stade_t,
    centre_entrainement          VARCHAR2(150),
    president_federation         VARCHAR2(100),
    site_federation              VARCHAR2(200),
    hymne_national               VARCHAR2(100),
    equipementier                VARCHAR2(100),
    effectif_joueurs             NUMBER,
    derniere_maj_classement_fifa DATE,
    OVERRIDING MEMBER FUNCTION getCategorieEquipe() RETURN VARCHAR2,
    MEMBER FUNCTION getConfederation() RETURN VARCHAR2,
    MEMBER FUNCTION getEntraineur() RETURN VARCHAR2,
    MEMBER FUNCTION getTitresMajeurs() RETURN VARCHAR2,
    MEMBER FUNCTION getHistoireCDM() RETURN VARCHAR2,
    MEMBER FUNCTION getHistoireContinentale() RETURN VARCHAR2,
    MEMBER FUNCTION getEffectifJoueurs() RETURN VARCHAR2,
    MEMBER FUNCTION estQualifieCDM() RETURN NUMBER,
    MEMBER FUNCTION estQualifieContinent() RETURN NUMBER,
    MEMBER FUNCTION mettreAJourClassementFIFA() RETURN VARCHAR2,
    MEMBER FUNCTION appelerJoueurs() RETURN VARCHAR2
) NOT FINAL;
/

-- 29. Poste_t
CREATE OR REPLACE TYPE Poste_t AS OBJECT (
    poste_id              NUMBER,
    code                  VARCHAR2(10),
    libelle               VARCHAR2(50),
    zone                  VARCHAR2(20),
    numero_traditionnel   NUMBER,
    role_specialise       VARCHAR2(50),
    est_obligatoire       NUMBER(1),
    niveau_responsabilite NUMBER,
    MEMBER FUNCTION getInfosPoste() RETURN VARCHAR2,
    MEMBER FUNCTION getZone() RETURN VARCHAR2,
    MEMBER FUNCTION getNumeroTraditionnel() RETURN NUMBER,
    MEMBER FUNCTION estPosteDefensif() RETURN NUMBER,
    MEMBER FUNCTION estPosteOffensif() RETURN NUMBER
);
/

-- 30. ContratJoueur_t
CREATE OR REPLACE TYPE ContratJoueur_t AS OBJECT (
    contrat_id             NUMBER,
    joueur_ref             REF Joueur_t,
    club_ref               REF Club_t,
    date_debut             DATE,
    date_fin               DATE,
    salaire_annuel_brut    NUMBER(12,2),
    prime_signature        NUMBER(12,2),
    clause_liberatoire     NUMBER(12,2),
    clause_non_concurrence NUMBER(1),
    option_renouvellement  NUMBER(1),
    est_actif              NUMBER(1),
    MEMBER FUNCTION getSalaireMensuel() RETURN NUMBER,
    MEMBER FUNCTION estContratActif() RETURN NUMBER,
    MEMBER FUNCTION getMontantClause() RETURN NUMBER
);
/

-- 31. Transfert_t
CREATE OR REPLACE TYPE Transfert_t AS OBJECT (
    transfert_id                NUMBER,
    joueur_ref                  REF Joueur_t,
    club_origine_ref            REF Club_t,
    club_destination_ref        REF Club_t,
    date_transfert              DATE,
    indemnite_transfert         NUMBER(12,2),
    bonus_performance           NUMBER(12,2),
    pourcentage_revente_future  NUMBER(5,2),
    statut                      VARCHAR2(30),
    fenetre_mercato             VARCHAR2(20),
    MEMBER FUNCTION getIndemniteTotale() RETURN NUMBER,
    MEMBER FUNCTION estTransfertTermine() RETURN NUMBER,
    MEMBER FUNCTION getPourcentageSellOn() RETURN NUMBER
);
/

-- 32. Blessure_t
CREATE OR REPLACE TYPE Blessure_t AS OBJECT (
    blessure_id         NUMBER,
    joueur_ref          REF Joueur_t,
    type_blessure       VARCHAR2(100),
    gravite             VARCHAR2(30),
    date_blessure       DATE,
    date_retour_prevue  DATE,
    matchs_manques      NUMBER,
    diagnostic          VARCHAR2(500),
    traitement          VARCHAR2(500),
    medecin_ref         REF StaffMedical_t,
    MEMBER FUNCTION getTypeBlessure() RETURN VARCHAR2,
    MEMBER FUNCTION estGrave() RETURN NUMBER,
    MEMBER FUNCTION getJoursIndisponibilite() RETURN NUMBER
);
/

-- 33. EquipeReserve_t
CREATE OR REPLACE TYPE EquipeReserve_t AS OBJECT (
    equipe_reserve_id  NUMBER,
    club_ref           REF Club_t,
    categorie_age      VARCHAR2(50),
    competition_ref    REF Competition_t,
    entraineur_ref     REF Entraineur_t,
    lieu_entrainement  VARCHAR2(255),
    joueurs_promovables NUMBER,
    MEMBER FUNCTION getCategorie() RETURN VARCHAR2,
    MEMBER FUNCTION estEnCompetition() RETURN NUMBER,
    MEMBER FUNCTION getJoueursPromovables() RETURN NUMBER
);
/

-- ============================================================================
-- PACKAGE 5 : COMPETITIONS & MATCHS
-- ============================================================================

-- 34. Competition_t (Abstraite)
CREATE OR REPLACE TYPE Competition_t AS OBJECT (
    competition_id               NUMBER,
    nom                          VARCHAR2(100),
    saison                       VARCHAR2(20),
    format_type                  VARCHAR2(50),
    categorie_genre              VARCHAR2(20),
    confederation_ref            REF Confederation_t,
    federation_nationale_ref     REF AssociationNationale_t,
    description_format           VARCHAR2(500),
    nb_equipes                   NUMBER,
    places_promotion             NUMBER,
    places_relégation            NUMBER,
    places_qualification_europe  NUMBER,
    sponsor_titre                VARCHAR2(200),
    droits_tv                    NUMBER(12,2),
    prime_argent                 NUMBER(12,2),
    champion_saison_ref          REF Equipe_t,
    vice_champion_saison_ref     REF Equipe_t,
    est_active                   NUMBER(1),
    date_debut                   DATE,
    date_fin                     DATE,
    NOT INSTANTIABLE MEMBER FUNCTION getRegles() RETURN VARCHAR2,
    NOT INSTANTIABLE MEMBER FUNCTION getEnteteCompetition() RETURN VARCHAR2,
    NOT INSTANTIABLE MEMBER FUNCTION getFormatCompetition() RETURN VARCHAR2,
    NOT INSTANTIABLE MEMBER FUNCTION getReglesPromotionRelégation() RETURN VARCHAR2,
    NOT INSTANTIABLE MEMBER FUNCTION getEquipesQualifiees() RETURN VARCHAR2,
    NOT INSTANTIABLE MEMBER FUNCTION getChampion() RETURN VARCHAR2,
    NOT INSTANTIABLE MEMBER FUNCTION getPrimeTotale() RETURN NUMBER,
    NOT INSTANTIABLE MEMBER FUNCTION estActive() RETURN NUMBER,
    NOT INSTANTIABLE MEMBER FUNCTION calculerClassement() RETURN VARCHAR2,
    NOT INSTANTIABLE MEMBER FUNCTION getTypeCompetition() RETURN VARCHAR2
) NOT INSTANTIABLE NOT FINAL;
/

-- 35. Championnat_t
CREATE OR REPLACE TYPE Championnat_t UNDER Competition_t (
    code_division                VARCHAR2(20),
    niveau                       NUMBER,
    pts_victoire                 NUMBER,
    pts_nul                      NUMBER,
    pts_defaite                  NUMBER,
    playoffs_actives           NUMBER(1),
    nb_equipes_playoffs          NUMBER,
    limite_jouers_etrangers      NUMBER,
    replacements_autorises       NUMBER,
    fenetre_mercato_ete_debut    DATE,
    fenetre_mercato_ete_fin      DATE,
    fenetre_mercato_hiver_debut  DATE,
    fenetre_mercato_hiver_fin    DATE,
    OVERRIDING MEMBER FUNCTION getRegles() RETURN VARCHAR2,
    MEMBER FUNCTION getSystemePoints() RETURN VARCHAR2,
    MEMBER FUNCTION getEquipesPromues() RETURN VARCHAR2,
    MEMBER FUNCTION getEquipesReléguees() RETURN VARCHAR2,
    MEMBER FUNCTION getPlacesEurope() RETURN VARCHAR2,
    MEMBER FUNCTION estFenetreMercatoOuverte() RETURN NUMBER,
    MEMBER FUNCTION getClassement() RETURN VARCHAR2,
    MEMBER FUNCTION getMeilleurButeur() RETURN VARCHAR2,
    MEMBER FUNCTION getMeilleurPasseur() RETURN VARCHAR2,
    OVERRIDING MEMBER FUNCTION getTypeCompetition() RETURN VARCHAR2
) NOT FINAL;
/

-- 36. Coupe_t
CREATE OR REPLACE TYPE Coupe_t UNDER Competition_t (
    deux_manches           NUMBER(1),
    prolongation_actives   NUMBER(1),
    regle_but_exterieur    NUMBER(1),
    prolongation           NUMBER(1),
    tirs_au_but_actives    NUMBER(1),
    replay_match           NUMBER(1),
    place_europe           NUMBER(1),
    nb_tours               NUMBER,
    lieu_finale_ref        REF Stade_t,
    nom_trophée            VARCHAR2(200),
    champion_defendant_ref REF Equipe_t,
    date_finale            DATE,
    match_3e_place         NUMBER(1),
    regle_score_cumule     NUMBER(1),
    OVERRIDING MEMBER FUNCTION getRegles() RETURN VARCHAR2,
    MEMBER FUNCTION getFormatCoupe() RETURN VARCHAR2,
    MEMBER FUNCTION estQualifieEurope() RETURN NUMBER,
    MEMBER FUNCTION getNbTours() RETURN NUMBER,
    MEMBER FUNCTION getLieuFinale() RETURN VARCHAR2,
    MEMBER FUNCTION estReplayAutorise() RETURN NUMBER,
    MEMBER FUNCTION getChampionDefendant() RETURN VARCHAR2,
    MEMBER FUNCTION getScoreCumule() RETURN NUMBER,
    OVERRIDING MEMBER FUNCTION getTypeCompetition() RETURN VARCHAR2
) NOT FINAL;
/

-- 37. TypeMatch_t
CREATE OR REPLACE TYPE TypeMatch_t AS OBJECT (
    type_id               NUMBER,
    libelle               VARCHAR2(100),
    attribution_points    NUMBER(1),
    coefficient_uefa      NUMBER(5,2),
    diffusion_televisee   NUMBER(1),
    MEMBER FUNCTION getLibelle() RETURN VARCHAR2,
    MEMBER FUNCTION estCompetitionOfficielle() RETURN NUMBER
);
/

-- 38. Match_t
CREATE OR REPLACE TYPE Match_t AS OBJECT (
    match_id               NUMBER,
    date_match             TIMESTAMP,
    heure_coup_envoi       TIMESTAMP,
    statut                 VARCHAR2(30),
    buts_domicile          NUMBER,
    buts_exterieur         NUMBER,
    score_mi_temps_domicile NUMBER,
    score_mi_temps_exterieur NUMBER,
    score_prolongation_domicile NUMBER,
    score_prolongation_exterieur NUMBER,
    affluence              NUMBER,
    conditions_meteo       VARCHAR2(50),
    chaine_diffusion       VARCHAR2(100),
    competition_ref        REF Competition_t,
    installation_ref       REF InstallationSportive_t,
    arbitre_ref            REF Arbitre_t,
    arbitre_var_ref        REF Arbitre_t,
    quatrieme_officiel_ref REF Arbitre_t,
    delegue_match_ref      REF Personne_t,
    type_match_ref         REF TypeMatch_t,
    equipe_domicile_ref    REF Equipe_t,
    equipe_exterieur_ref   REF Equipe_t,
    MEMBER FUNCTION getTotalGoals() RETURN NUMBER,
    MEMBER FUNCTION getWinnerTeamId() RETURN NUMBER,
    MEMBER PROCEDURE setMatchFinished(p_home NUMBER, p_away NUMBER),
    MEMBER FUNCTION getHalftimeScore() RETURN VARCHAR2,
    MEMBER FUNCTION isMatchPostponed() RETURN NUMBER
);
/

-- 39. MatchDetail_t (Association 1:N)
CREATE OR REPLACE TYPE MatchDetail_t AS OBJECT (
    detail_id              NUMBER,
    match_ref              REF Match_t,
    equipe_ref             REF Equipe_t,
    role_cote              VARCHAR2(20),
    buts_marques           NUMBER,
    penalty_marques        NUMBER,
    capitaine_ref          REF Joueur_t,
    gardien_ref            REF Joueur_t,
    assistant_arbitre_1_ref REF AssistantArbitrage_t,
    assistant_arbitre_2_ref REF AssistantArbitrage_t,
    homme_du_match_ref     REF Joueur_t,
    cartons_jaunes         NUMBER,
    cartons_rouges         NUMBER,
    MEMBER FUNCTION getPerformanceSummary() RETURN VARCHAR2
);
/

-- 40. StatistiquesMatch_t
CREATE OR REPLACE TYPE StatistiquesMatch_t AS OBJECT (
    stat_id            NUMBER,
    match_ref          REF Match_t,
    equipe_ref         REF Equipe_t,
    possession_pct     NUMBER(5,2),
    tirs_totaux        NUMBER,
    tirs_cadres        NUMBER,
    corners            NUMBER,
    fautes_commises    NUMBER,
    hors_jeu           NUMBER,
    cartons_jaunes     NUMBER,
    cartons_rouges     NUMBER,
    fautes_subies      NUMBER,
    passes_completes   NUMBER,
    pass_accuracy      NUMBER(5,2),
    dribble_success    NUMBER,
    tackles_won        NUMBER,
    clearances         NUMBER,
    saves              NUMBER,
    penalties_conceded NUMBER,
    offsides_for       NUMBER,
    MEMBER FUNCTION getEfficiencyRating() RETURN NUMBER,
    MEMBER FUNCTION getDominanceIndex() RETURN NUMBER,
    MEMBER FUNCTION getDisciplineScore() RETURN NUMBER,
    MEMBER FUNCTION getDefensiveActions() RETURN NUMBER
);
/

-- 41. Classement_t
CREATE OR REPLACE TYPE Classement_t AS OBJECT (
    classement_id               NUMBER,
    competition_ref             REF Competition_t,
    equipe_ref                  REF Equipe_t,
    matchs_joues                NUMBER,
    victoires                   NUMBER,
    nuls                        NUMBER,
    defaites                    NUMBER,
    buts_pour                   NUMBER,
    buts_contre                 NUMBER,
    points                      NUMBER,
    difference_buts             NUMBER,
    forme_5_derniers            VARCHAR2(20),
    position                    NUMBER,
    points_per_game             NUMBER(5,2),
    clean_sheets                NUMBER,
    both_teams_scored_count     NUMBER,
    over_25_count               NUMBER,
    methodologie                VARCHAR2(100),
    derniere_mise_a_jour        DATE,
    MEMBER FUNCTION getRulesSummary() RETURN VARCHAR2,
    MEMBER FUNCTION getWinRate() RETURN NUMBER,
    MEMBER FUNCTION getFormTrend() RETURN VARCHAR2,
    MEMBER FUNCTION getGoalAverage() RETURN NUMBER,
    MEMBER FUNCTION isEuropeanQualified() RETURN NUMBER,
    MEMBER FUNCTION isRelegationZone() RETURN NUMBER
);
/

-- ============================================================================
-- PACKAGE 6 : EVENEMENTS & STATISTIQUES
-- ============================================================================

-- 42. EvenementJeu_t (Abstraite)
CREATE OR REPLACE TYPE EvenementJeu_t AS OBJECT (
    evenement_id         NUMBER,
    minute               NUMBER,
    mi_temps             NUMBER,
    coord_x              NUMBER(5,2),
    coord_y              NUMBER(5,2),
    xg                   NUMBER(5,2),
    type_passe           VARCHAR2(50),
    partie_corps         VARCHAR2(30),
    duel_gagne           NUMBER(1),
    pression_appliquee   NUMBER(1),
    est_decisif          NUMBER(1),
    statut_revue_video   VARCHAR2(50),
    check_var            NUMBER(1),
    match_ref            REF Match_t,
    equipe_ref           REF Equipe_t,
    joueur_ref           REF Joueur_t,
    NOT INSTANTIABLE MEMBER FUNCTION getResumeEvenement() RETURN VARCHAR2,
    MEMBER FUNCTION formatterHeureEvenement() RETURN VARCHAR2,
    MEMBER FUNCTION getCoordonnees() RETURN VARCHAR2,
    MEMBER FUNCTION getValeurXG() RETURN NUMBER,
    MEMBER FUNCTION estReviseVAR() RETURN NUMBER,
    MEMBER FUNCTION getZone() RETURN VARCHAR2
) NOT INSTANTIABLE NOT FINAL;
/

-- 43. But_t
CREATE OR REPLACE TYPE But_t UNDER EvenementJeu_t (
    type_but               VARCHAR2(30),
    description_but        VARCHAR2(500),
    distance_tir           NUMBER(5,2),
    precision_tir          NUMBER(5,2),
    xg_but                 NUMBER(5,2),
    partie_corps_but       VARCHAR2(30),
    type_passe_decisive    VARCHAR2(50),
    momentum_but           VARCHAR2(50),
    type_celebration       VARCHAR2(50),
    raison_annulation      VARCHAR2(200),
    hors_jeu               NUMBER(1),
    technologie_ligne_but  NUMBER(1),
    passeur_ref            REF Joueur_t,
    OVERRIDING MEMBER FUNCTION getResumeEvenement() RETURN VARCHAR2,
    MEMBER FUNCTION getQualiteTir() RETURN NUMBER,
    MEMBER FUNCTION estButRefuse() RETURN NUMBER,
    MEMBER FUNCTION getTypeCelebration() RETURN VARCHAR2,
    MEMBER FUNCTION etaitHorsJeu() RETURN NUMBER
) NOT FINAL;
/

-- 44. Carton_t
CREATE OR REPLACE TYPE Carton_t UNDER EvenementJeu_t (
    expulsion              NUMBER(1),
    type_carte             VARCHAR2(20),
    cartes_precedentes     NUMBER,
    jaunes_accumulees      NUMBER,
    matchs_suspension      NUMBER,
    temps_decision_arbitre NUMBER,
    appel_possible         NUMBER(1),
    resultat_appel         VARCHAR2(50),
    points_discipline      NUMBER,
    debut_suspension       DATE,
    fin_suspension         DATE,
    OVERRIDING MEMBER FUNCTION getResumeEvenement() RETURN VARCHAR2,
    MEMBER FUNCTION getPointsReservation() RETURN NUMBER,
    MEMBER FUNCTION getPointsTotal() RETURN NUMBER,
    MEMBER FUNCTION estSuspendu() RETURN NUMBER,
    MEMBER FUNCTION peutFaireAppel() RETURN NUMBER,
    MEMBER FUNCTION getPeriodeSuspension() RETURN VARCHAR2
) NOT FINAL;
/

-- 45. Remplacement_t
CREATE OR REPLACE TYPE Remplacement_t UNDER EvenementJeu_t (
    flag_entree_sortie   VARCHAR2(10),
    joueur_entrant_ref   REF Joueur_t,
    joueur_sortant_ref   REF Joueur_t,
    type_substitution    VARCHAR2(30),
    raison_tactique      VARCHAR2(200),
    type_blessure        VARCHAR2(50),
    gravite_blessure     VARCHAR2(50),
    date_retour_prevue   DATE,
    staff_medical_notifie NUMBER(1),
    duree_echauffement   NUMBER,
    ordre_substitution   NUMBER,
    OVERRIDING MEMBER FUNCTION getResumeEvenement() RETURN VARCHAR2,
    MEMBER FUNCTION estTactical() RETURN NUMBER,
    MEMBER FUNCTION estInjury() RETURN NUMBER,
    MEMBER FUNCTION getInjurySeverity() RETURN VARCHAR2,
    MEMBER FUNCTION getExpectedReturnDate() RETURN DATE
) NOT FINAL;
/

-- 46. TirAuBut_t
CREATE OR REPLACE TYPE TirAuBut_t UNDER EvenementJeu_t (
    numero_tir         NUMBER,
    est_marque         NUMBER(1),
    round_shootout     NUMBER,
    cote_equipe        VARCHAR2(10),
    gardien_ref        REF Joueur_t,
    cote_gardien       VARCHAR2(10),
    placement_ballon   VARCHAR2(50),
    puissance_tir      NUMBER,
    precision_tir      NUMBER,
    niveau_pression    NUMBER,
    etat_psychologique VARCHAR2(50),
    resultat_tir_precedent VARCHAR2(20),
    phase_shootout     VARCHAR2(30),
    OVERRIDING MEMBER FUNCTION getResumeEvenement() RETURN VARCHAR2,
    MEMBER FUNCTION getQualiteTir() RETURN NUMBER,
    MEMBER FUNCTION estDecisiveKick() RETURN NUMBER,
    MEMBER FUNCTION getPressureLevel() RETURN NUMBER,
    MEMBER FUNCTION getShootoutPhase() RETURN VARCHAR2
) NOT FINAL;
/

-- 47. ArbitreVideo_t
CREATE OR REPLACE TYPE ArbitreVideo_t AS OBJECT (
    arbitre_video_id    NUMBER,
    arbitre_ref         REF Arbitre_t,
    date_certification_var DATE,
    matchs_variables    NUMBER,
    matchs_avars        NUMBER,
    club_origine        VARCHAR2(100),
    MEMBER FUNCTION getNiveauCertification() RETURN VARCHAR2,
    MEMBER FUNCTION estCertifieVAR() RETURN NUMBER,
    MEMBER FUNCTION getExperienceVAR() RETURN NUMBER
);
/

-- 48. ActionTactique_t
CREATE OR REPLACE TYPE ActionTactique_t AS OBJECT (
    action_id     NUMBER,
    match_ref     REF Match_t,
    equipe_ref    REF Equipe_t,
    type_action   VARCHAR2(50),
    minute        NUMBER,
    duree         NUMBER,
    zone_terrain  VARCHAR2(30),
    resultat      VARCHAR2(50),
    joueurs_impliques VARCHAR2(500),
    MEMBER FUNCTION getTypeAction() RETURN VARCHAR2,
    MEMBER FUNCTION getDuree() RETURN NUMBER,
    MEMBER FUNCTION getResultat() RETURN VARCHAR2
);
/

-- 49. OccasionBut_t
CREATE OR REPLACE TYPE OccasionBut_t AS OBJECT (
    occasion_id    NUMBER,
    match_ref      REF Match_t,
    equipe_ref     REF Equipe_t,
    joueur_ref     REF Joueur_t,
    minute         NUMBER,
    xg             NUMBER(5,2),
    type_occasion  VARCHAR2(50),
    resultat       VARCHAR2(50),
    passeur_ref    REF Joueur_t,
    MEMBER FUNCTION getXGValue() RETURN NUMBER,
    MEMBER FUNCTION getResultatOccasion() RETURN VARCHAR2,
    MEMBER FUNCTION estOccasionNette() RETURN NUMBER
);
/

-- ============================================================================
-- PACKAGE 7 : PARIS SPORTIFS & FINANCE
-- ============================================================================

-- 50. Bookmaker_t
CREATE OR REPLACE TYPE Bookmaker_t AS OBJECT (
    bookmaker_id         NUMBER,
    nom                  VARCHAR2(100),
    code_abbr            VARCHAR2(15),
    numero_licence       VARCHAR2(50),
    date_expiration_licence DATE,
    pays_operation       VARCHAR2(100),
    mise_min             NUMBER(10,2),
    mise_max             NUMBER(12,2),
    delai_paiement       NUMBER,
    taux_commission      NUMBER(5,2),
    methodes_paiement    VARCHAR2(200),
    app_mobile_disponible NUMBER(1),
    live_betting_disponible NUMBER(1),
    note_client          NUMBER(3,2),
    nb_reclamations      NUMBER,
    est_actif            NUMBER(1),
    MEMBER FUNCTION getBookmakerDetails() RETURN VARCHAR2,
    MEMBER FUNCTION getPayoutTime() RETURN NUMBER,
    MEMBER FUNCTION getCommissionAmount() RETURN NUMBER,
    MEMBER FUNCTION isLiveBettingAvailable() RETURN NUMBER,
    MEMBER FUNCTION getRating() RETURN NUMBER,
    MEMBER FUNCTION canAcceptBet() RETURN NUMBER
);
/

-- 51. MarchePari_t
CREATE OR REPLACE TYPE MarchePari_t AS OBJECT (
    marche_id         NUMBER,
    code              VARCHAR2(20),
    libelle           VARCHAR2(100),
    description       VARCHAR2(500),
    categorie         VARCHAR2(50),
    is_live           NUMBER(1),
    min_odd           NUMBER(6,2),
    max_odd           NUMBER(6,2),
    settlement_rule   VARCHAR2(200),
    void_condition    VARCHAR2(200),
    max_stake         NUMBER(10,2),
    is_popular        NUMBER(1),
    derniere_mise_a_jour TIMESTAMP,
    MEMBER FUNCTION getCategory() RETURN VARCHAR2,
    MEMBER FUNCTION isLiveMarket() RETURN NUMBER,
    MEMBER FUNCTION getSettlementRule() RETURN VARCHAR2,
    MEMBER FUNCTION canPlaceBet() RETURN NUMBER
);
/

-- 52. CoteMatch_t (Association N:M)
CREATE OR REPLACE TYPE CoteMatch_t AS OBJECT (
    cote_id           NUMBER,
    match_ref         REF Match_t,
    bookmaker_ref     REF Bookmaker_t,
    marche_ref        REF MarchePari_t,
    selection_libelle VARCHAR2(100),
    cote_valeur       NUMBER(6,2),
    date_maj          TIMESTAMP,
    type_marche       VARCHAR2(50),
    cote_initiale     NUMBER(6,2),
    cote_actuelle     NUMBER(6,2),
    cote_cloture      NUMBER(6,2),
    volume_parie_domicile NUMBER(12,2),
    volume_parie_nul  NUMBER(12,2),
    volume_parie_exterieur NUMBER(12,2),
    probabilite_implicite NUMBER(6,4),
    cote_juste        NUMBER(6,2),
    marge_bookmaker   NUMBER(6,4),
    est_disponible    NUMBER(1),
    limite_mise       NUMBER(10,2),
    MEMBER FUNCTION calculateBookmakerMargin() RETURN NUMBER,
    MEMBER FUNCTION getImpliedProbability() RETURN NUMBER,
    MEMBER FUNCTION isValueBet() RETURN NUMBER,
    MEMBER FUNCTION getVolumeDistribution() RETURN VARCHAR2,
    MEMBER PROCEDURE updateOdd()
);
/

-- 53. PariCombine_t
CREATE OR REPLACE TYPE PariCombine_t AS OBJECT (
    pari_id         NUMBER,
    joueur_ref      REF Personne_t,
    date_pari       TIMESTAMP,
    mise            NUMBER(10,2),
    cote_totale     NUMBER(10,2),
    gain_potentiel  NUMBER(12,2),
    nb_selections   NUMBER,
    statut          VARCHAR2(30),
    date_resultat   DATE,
    MEMBER FUNCTION getCoteTotale() RETURN NUMBER,
    MEMBER FUNCTION getGainPotentiel() RETURN NUMBER,
    MEMBER FUNCTION estGagnant() RETURN NUMBER
);
/

-- 54. GrillePari_t
CREATE OR REPLACE TYPE GrillePari_t AS OBJECT (
    grille_id        NUMBER,
    nom_grille       VARCHAR2(100),
    date_grille      DATE,
    nb_matchs        NUMBER,
    prix_participation NUMBER(6,2),
    cagnotte         NUMBER(12,2),
    nb_gagnants      NUMBER,
    date_resultat    DATE,
    MEMBER FUNCTION getCagnotte() RETURN NUMBER,
    MEMBER FUNCTION getNbGagnants() RETURN NUMBER,
    MEMBER FUNCTION estGrilleTerminee() RETURN NUMBER
);
/

-- 55. HistoriqueCote_t
CREATE OR REPLACE TYPE HistoriqueCote_t AS OBJECT (
    historique_id      NUMBER,
    cote_ref           REF CoteMatch_t,
    valeur_anterieure  NUMBER(6,2),
    valeur_nouvelle    NUMBER(6,2),
    date_changement    TIMESTAMP,
    raison_changement  VARCHAR2(200),
    MEMBER FUNCTION getValeurNouvelle() RETURN NUMBER,
    MEMBER FUNCTION getDateChangement() RETURN TIMESTAMP,
    MEMBER FUNCTION getRaison() RETURN VARCHAR2
);
/

-- 56. LimiteMise_t
CREATE OR REPLACE TYPE LimiteMise_t AS OBJECT (
    limite_id     NUMBER,
    bookmaker_ref REF Bookmaker_t,
    marche_ref    REF MarchePari_t,
    limite_min    NUMBER(10,2),
    limite_max    NUMBER(12,2),
    date_application DATE,
    MEMBER FUNCTION getLimiteMin() RETURN NUMBER,
    MEMBER FUNCTION getLimiteMax() RETURN NUMBER,
    MEMBER FUNCTION estDansLimites() RETURN NUMBER
);
/

-- 57. Sponsor_t
CREATE OR REPLACE TYPE Sponsor_t AS OBJECT (
    sponsor_id        NUMBER,
    nom               VARCHAR2(100),
    secteur_activite  VARCHAR2(100),
    pays_origine      VARCHAR2(100),
    budget_annuel     NUMBER(12,2),
    date_debut_contrat DATE,
    date_fin_contrat  DATE,
    type_partenariat  VARCHAR2(50),
    MEMBER FUNCTION getSecteur() RETURN VARCHAR2,
    MEMBER FUNCTION estPartenariatActif() RETURN NUMBER,
    MEMBER FUNCTION getDureeContrat() RETURN NUMBER
);
/

-- ============================================================================
-- PACKAGE 8 : BILLETTERIE & ADMINISTRATION
-- ============================================================================

-- 58. Equipementier_t
CREATE OR REPLACE TYPE Equipementier_t AS OBJECT (
    equipementier_id  NUMBER,
    nom               VARCHAR2(100),
    pays_origine      VARCHAR2(100),
    date_debut_contrat DATE,
    date_fin_contrat  DATE,
    valeur_contrat    NUMBER(12,2),
    fournit_maillot   NUMBER(1),
    fournit_entrainement NUMBER(1),
    fournit_voyage    NUMBER(1),
    MEMBER FUNCTION getNomMarque() RETURN VARCHAR2,
    MEMBER FUNCTION estContratActif() RETURN NUMBER,
    MEMBER FUNCTION getValeurAnnuelle() RETURN NUMBER
);
/

-- 59. Tenue_t
CREATE OR REPLACE TYPE Tenue_t AS OBJECT (
    tenue_id               NUMBER,
    club_ref               REF Club_t,
    saison                 VARCHAR2(20),
    type_tenue             VARCHAR2(30),
    couleur_principale     VARCHAR2(50),
    couleur_secondaire     VARCHAR2(50),
    sponsor_maillot_ref    REF Sponsor_t,
    logo_equipementier_ref REF Equipementier_t,
    prix_vente_public      NUMBER(10,2),
    MEMBER FUNCTION getTypeTenue() RETURN VARCHAR2,
    MEMBER FUNCTION getPrixPublic() RETURN NUMBER,
    MEMBER FUNCTION estTenueDomicile() RETURN NUMBER
);
/

-- 60. Billet_t
CREATE OR REPLACE TYPE Billet_t AS OBJECT (
    billet_id      NUMBER,
    match_ref      REF Match_t,
    categorie_place VARCHAR2(30),
    tribune        VARCHAR2(50),
    rang           NUMBER,
    numero_place   NUMBER,
    prix           NUMBER(10,2),
    date_achat     DATE,
    est_vendu      NUMBER(1),
    nom_acheteur   VARCHAR2(100),
    MEMBER FUNCTION getPrix() RETURN NUMBER,
    MEMBER FUNCTION estDisponible() RETURN NUMBER,
    MEMBER FUNCTION getInfoPlace() RETURN VARCHAR2
);
/

-- 61. Abonnement_t
CREATE OR REPLACE TYPE Abonnement_t AS OBJECT (
    abonnement_id   NUMBER,
    supporter_ref   REF Personne_t,
    club_ref        REF Club_t,
    categorie       VARCHAR2(50),
    prix_annuel     NUMBER(10,2),
    date_debut      DATE,
    date_fin        DATE,
    places_attribuees NUMBER,
    MEMBER FUNCTION getPrixMensuel() RETURN NUMBER,
    MEMBER FUNCTION estActif() RETURN NUMBER,
    MEMBER FUNCTION getPlaces() RETURN NUMBER
);
/

-- 62. ServiceSecurite_t
CREATE OR REPLACE TYPE ServiceSecurite_t AS OBJECT (
    securite_id        NUMBER,
    nom_prenom         VARCHAR2(100),
    qualification      VARCHAR2(100),
    match_ref          REF Match_t,
    zone_responsabilite VARCHAR2(100),
    heures_travail     NUMBER,
    MEMBER FUNCTION getQualification() RETURN VARCHAR2,
    MEMBER FUNCTION getHeuresMensuelles() RETURN NUMBER
);
/

-- 63. HospitaliteVIP_t
CREATE OR REPLACE TYPE HospitaliteVIP_t AS OBJECT (
    hospitalite_id     NUMBER,
    nom                VARCHAR2(150),
    stade_ref          REF Stade_t,
    capacite           NUMBER,
    type_zone          VARCHAR2(50),
    prix_location_match NUMBER(10,2),
    services_inclus    VARCHAR2(500),
    est_disponible     NUMBER(1),
    MEMBER FUNCTION getCapacite() RETURN NUMBER,
    MEMBER FUNCTION getPrixLocation() RETURN NUMBER,
    MEMBER FUNCTION getServicesInclus() RETURN VARCHAR2,
    MEMBER FUNCTION estDisponible() RETURN NUMBER
);
/

-- 64. ServiceNutrition_t
CREATE OR REPLACE TYPE ServiceNutrition_t AS OBJECT (
    nutrition_id     NUMBER,
    nom_nutritionniste VARCHAR2(100),
    club_ref         REF Club_t,
    specialite       VARCHAR2(100),
    plans_repas      VARCHAR2(1000),
    suivi_poids      NUMBER(1),
    supplements      VARCHAR2(500),
    consultations_par_semaine NUMBER,
    MEMBER FUNCTION getSpecialite() RETURN VARCHAR2,
    MEMBER FUNCTION getPlansRepas() RETURN VARCHAR2,
    MEMBER FUNCTION getNbConsultations() RETURN NUMBER
);
/

-- 65. DroitsMedia_t
CREATE OR REPLACE TYPE DroitsMedia_t AS OBJECT (
    media_id         NUMBER,
    diffuseur        VARCHAR2(150),
    competition_ref  REF Competition_t,
    montant_contrat  NUMBER(12,2),
    date_debut       DATE,
    date_fin         DATE,
    exclusivite      NUMBER(1),
    plateformes      VARCHAR2(500),
    MEMBER FUNCTION getMontantContrat() RETURN NUMBER,
    MEMBER FUNCTION estExclusif() RETURN NUMBER,
    MEMBER FUNCTION getPlateformes() RETURN VARCHAR2
);
/

-- Fin du script 02_creation_types_tables_contraintes_ref.sql
