# AGENTS.md — Projet GlobalFoot

## Présentation

Ce repository contient le projet **GlobalFoot** : un modèle de données de gestion de football professionnel implémenté en **Oracle Objet-relationnel (SQL3)** avec un diagramme UML unifié en PlantUML.

Réalisé dans le cadre du **Mastère Professionnel M1 MDLNT** (Développement Logiciel et Nouvelles Technologies) à l'**ISI - Institut Supérieur d'Informatique, Université Tunis El Manar**.

**Auteur :** NEFZI Iyed  
**Emails :** nefziiyed0@gmail.com | nefzi.iyed@etudiant-isi.utm.tn

Le modèle répond à l'ensemble des **19 critères d'évaluation** de l'activité Atelier (BDOO) :

| Domaine | Critères |
|---------|----------|
| **Diagramme de classes** | Originalité, hiérarchie de classes, association 1:N, association N:M, méthodes membre/statique/constructeur |
| **Script de création** | Types/classes et sous-classes, types REF, tables + contraintes PK et références |
| **Trigger clé primaire** | Contrôle de la clé primaire de la table relation plusieurs-à-plusieurs |
| **Mise à jour** | INSERT INTO, UPDATE et/ou DELETE |
| **Interrogation** | TREAT, OBJECT_VALUE, IS OF sur la hiérarchie ; REF sur les classes liées |
| **Collections** | TYPE TABLE imbriquées, requêtes de désemboîtement TABLE(), CURSOR |
| **Méthodes** | Constructeurs, membres, statiques, MAP/ORDER, OVERRIDING sur NOT FINAL |
| **Bloc PL/SQL** | Test de toutes les méthodes (constructeurs, statiques, membres, comparaison) |
| **Vues objet** | Vue objet correcte + trigger INSTEAD OF + insertion via vue |

## Structure des dossiers

```
GlobalFoot_Styled/
├── AGENTS.md
├── README.md
├── theme.sty                     # Styling extrait du dossier rapport/
├── main.tex                      # Rapport principal reconstruit
├── capa.tex                      # Page de garde (ISI - UT M)
├── rosto.tex                     # Page de titre
├── resumo.tex                    # Résumé
├── abreviaturas.tex              # Liste des acronymes
├── references.bib                # Bibliographie
├── annexes.tex                   # Annexes
├── chapitres/
│   ├── chap1_introduction.tex
│   ├── chap2_analyse_specification.tex
│   ├── chap3_conception_et_modules.tex
│   ├── chap4_modele_donnees_graphe.tex
│   └── chap5_conclusion.tex
├── scripts/
│   ├── 00_run_all.sql
│   ├── 00_verify_conformity.sql
│   ├── 01_create_user_globalfoot.sql
│   ├── 02_creation_types_tables_contraintes_ref.sql
│   ├── 03_createclass.sql
│   ├── 04_triggers.sql
│   ├── 12_insert_update_delete.sql
│   ├── rollback_globalfoot.sql
│   └── insert_data/
│       └── 00_run_all_insert.sql
└── diagrams/
    └── sources/
        ├── package1_governance.puml
        ├── package2_infrastructures.puml
        ├── package3_personnes.puml
        ├── package4_equipes.puml
        ├── package5_competitions.puml
        ├── package6_evenements.puml
        ├── package7_paris_finance.puml
        ├── package8_billetterie.puml
        └── project_globalfoot_complet.puml
```

## Stack technique

- **SGBD :** Oracle Database (Objet-relationnel, SQL3, PL/SQL)
- **Types :** `CREATE OR REPLACE TYPE ... AS OBJECT` avec héritage `UNDER`, `NOT INSTANTIABLE NOT FINAL`, `REF`, `SCOPE`
- **Tables :** `CREATE TABLE ... OF type_t` avec PK, NOT NULL, UNIQUE, CHECK, REFERENCES, SCOPE
- **Collections :** `TYPE ... IS TABLE OF ...` imbriquées, requêtes `TABLE()`, `CURSOR`
- **Intégrité métier :** Triggers PL/SQL (validation formats, unicité composite, anti-suppression, cohérence arithmétique)
- **Modélisation :** PlantUML (6 diagrammes par package + 1 diagramme unifié)
- **Rapport :** LaTeX (classe book, thème rouge/noir/blanc, BibLaTeX)

## Commandes

Aucune commande de build n'est configurée (pas de pom.xml/package.json). Les scripts SQL s'exécutent dans l'ordre suivant sur Oracle :

1. `scripts/01_create_user_globalfoot.sql`
2. `scripts/02_creation_types_tables_contraintes_ref.sql`
3. `scripts/03_createclass.sql`
4. `scripts/04_triggers.sql`
5. `scripts/insert_data/00_run_all_insert.sql`
6. `scripts/12_insert_update_delete.sql`
7. `scripts/00_verify_conformity.sql`

## Not a git repo

Le répertoire n'est pas encore initialisé en tant que dépôt Git.
