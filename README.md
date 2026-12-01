# ⚽ GlobalFoot - Modèle de données de gestion de football professionnel
<img src="main_page-0001.jpg" alt="Main Page" width="50%" />
## Présentation

**GlobalFoot** est un système de gestion de football professionnel complet, modélisé en **bases de données orientées-objet (BDOO)** sous Oracle (SQL3). Il couvre la réalité quotidienne du football : gouvernance internationale (FIFA, confédérations, fédérations nationales), infrastructures sportives, acteurs (joueurs, entraîneurs, arbitres, staff médical), équipes (clubs et sélections nationales), compétitions (ligues, coupes), matchs et feuilles de match, événements de jeu (buts, cartons, remplacements, tirs au but), statistiques détaillées, paris sportifs et cotes, sponsoring, équipementiers, tenues, billetterie, sécurité et contrats/transferts de joueurs.

Le modèle comprend **6 packages fonctionnels**, une **hiérarchie de classes polymorphe** (5 classes abstraites), des **associations 1:N et N:M matérialisées**, des **références objet Oracle (REF)**, des **collections imbriquées**, et des **méthodes PL/SQL** (constructeurs, membres, statiques, MAP/ORDER, OVERRIDING).

## 📦 Structure des packages

| Package | Contenu principal |
|---------|-------------------|
| **1. Gouvernance & Infrastructures** | Confédération, Pays, Ville, InstallationSportive (abstraite), Stade, Lieu |
| **2. Acteurs & Équipes** | Personne (abstraite), Joueur, Manager, Entraîneur, Arbitre, AssistantArbitre, Poste, Équipe (abstraite), Club, ÉquipeNationale, ÉquipeEntraîneur (N:M), StaffMédical, Blessure, ContratJoueur, Transfert, Recruteur, RapportRecrutement, Dirigeant, CentreFormation, ÉquipeRéserve |
| **3. Compétitions & Matchs** | Compétition (abstraite), Ligue, Coupe, Match, MatchDetail (association 1:N), MatchDetailedStats, Résultat, TypeMatch |
| **4. Événements & Statistiques** | ÉvénementJeu (abstraite), But, Carton, Remplacement, TirsAuBut, ArbitreVideo |
| **5. Paris Sportifs & Cotes** | Bookmaker, MarchéPari, CoteMatch (association N:M) |
| **6. Administration & Billetterie** | Sponsor, Équipementier, Tenue, Billet, Abonnement, ServiceSécurité |

## 🛠 Stack technique

- **SGBD :** Oracle Database (Objet-relationnel, PL/SQL)
- **Types objet :** `CREATE TYPE ... AS OBJECT` avec héritage `UNDER`, `NOT INSTANTIABLE NOT FINAL`, `REF`
- **Tables :** `CREATE TABLE ... OF type_t` avec contraintes PK, NOT NULL, UNIQUE, CHECK, REFERENCES, SCOPE
- **Collections :** `TYPE ... IS TABLE OF ...` imbriquées
- **Triggers :** Intégrité métier, clé primaire composite (N:M), anti-suppression, INSTEAD OF sur vues
- **Requêtes avancées :** `TREAT`, `OBJECT_VALUE`, `IS OF`, `REF`, `DEREF`, `VALUE()`, `TABLE()`, `CURSOR`
- **Vues :** Vues objet `OF type_t` avec déclencheur `INSTEAD OF INSERT`
- **Modélisation :** PlantUML (6 diagrammes par package + 1 diagramme unifié)
- **Rapport :** LaTeX (thème rouge/noir/blanc, 5 chapitres)

## 📁 Arborescence

```
.
├── README.md
├── .gitignore
├── diagrams/
│   └── sources/           # Diagrammes PlantUML (.puml)
├── sql/                   # Scripts Oracle BDOO
│   ├── 00_run_all.sql
│   ├── 00_verify_conformity.sql
│   ├── 01_create_user_globalfoot.sql
│   ├── 02_creation_types_tables_contraintes_ref.sql
│   ├── 03_createclass.sql
│   ├── 04_triggers.sql
│   ├── 12_insert_update_delete.sql
│   ├── 120_methods_test.sql
│   ├── 120_object_views.sql
│   ├── 120_queries_object.sql
│   ├── 121_collections_queries.sql
│   ├── rollback_globalfoot.sql
│   └── insert_data/
└── rapport/               # Rapport LaTeX
    ├── main.tex
    ├── chapitres/
    ├── figures/
    └── ...
```

## ✅ Critères d'évaluation de l'atelier couverts

Le projet a été conçu pour répondre à l'ensemble des 19 critères de l'activité Atelier :

1. **Diagramme de classes** original avec hiérarchie, associations 1:N et N:M, méthodes membre/statique/constructeur
2. **Script de création** : types, sous-classes, REF, tables, contraintes PK et références
3. **Trigger de clé primaire** sur table d'association plusieurs-à-plusieurs
4. **Mise à jour** : INSERT, UPDATE, DELETE
5. **Interrogation** : TREAT, OBJECT_VALUE, IS OF sur la hiérarchie ; REF sur les classes liées
6. **Collections imbriquées**, requêtes de désemboîtement (TABLE) et CURSOR
7. **Méthodes** : constructeurs, membres, statiques, MAP/ORDER, surcharge OVERRIDING
8. **Bloc PL/SQL** de test de toutes les méthodes
9. **Vues objet** + trigger INSTEAD OF utilisé pour l'insertion

## 🚀 Déploiement rapide (Oracle)

Exécuter les scripts depuis la racine du projet (ou adapter les chemins) :

```sql
-- 1. Créer l'utilisateur
@sql/01_create_user_globalfoot.sql

-- 2. Créer les types, tables et contraintes
@sql/02_creation_types_tables_contraintes_ref.sql

-- 3. Créer le corps des types (méthodes)
@sql/03_createclass.sql

-- 4. Créer les triggers d'intégrité et de PK
@sql/04_triggers.sql

-- 5. Alimenter la base
@sql/insert_data/00_run_all_insert.sql

-- 6. Tester UPDATE / DELETE
@sql/12_insert_update_delete.sql

-- 7. Interroger la base
@sql/120_queries_object.sql
@sql/121_collections_queries.sql

-- 8. Tester les méthodes
@sql/120_methods_test.sql

-- 9. Tester les vues objet
@sql/120_object_views.sql

-- 10. Vérifier la conformité
@sql/00_verify_conformity.sql
```

## 📄 Rapport

Le rapport détaillé (LaTeX) se trouve dans [`rapport/main.tex`](rapport/main.tex) et couvre la conception, l'implémentation Oracle BDOO, et la validation technique des 19 critères d'évaluation.

## 👥 Auteurs

Projet réalisé dans le cadre de l'activité Atelier BDOO (Bases de Données Orientées Objet).
