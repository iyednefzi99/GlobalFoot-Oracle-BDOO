# AGENTS.md — Rapport GlobalFoot

## Présentation

Ce dossier contient le **rapport LaTeX** du projet **GlobalFoot** : un modèle de données de gestion de football professionnel implémenté en **Oracle Objet-relationnel (SQL3)** avec un diagramme UML unifié en PlantUML.

Réalisé dans le cadre du **Mastère Professionnel M1 MDLNT** (Développement Logiciel et Nouvelles Technologies) à l'**ISI - Institut Supérieur d'Informatique, Université Tunis El Manar**.

**Auteur :** NEFZI Iyed  
**Emails :** nefziiyed0@gmail.com | nefzi.iyed@etudiant-isi.utm.tn

## Structure du dossier

```
rapport/
├── AGENTS.md
├── README.md
├── main.tex
├── theme.sty
├── capa.tex
├── resumo.tex
├── abreviaturas.tex
├── references.bib
├── annexes.tex
├── chapitres/
│   ├── chap1_introduction.tex
│   ├── chap2_analyse_specification.tex
│   ├── chap3_conception_et_modules.tex
│   ├── chap4_modele_donnees_graphe.tex
│   └── chap5_conclusion.tex
└── figures/
```

## Ressources canoniques du projet

Les scripts SQL et les diagrammes PlantUML sont centralisés à la racine du dépôt :

- Scripts SQL : `../sql/`
- Diagrammes PlantUML : `../diagrams/sources/`
- Documentation : `../docs/`

## Stack technique

- **SGBD :** Oracle Database (Objet-relationnel, SQL3, PL/SQL)
- **Modélisation :** PlantUML (9 diagrammes sources)
- **Rapport :** LaTeX (classe book, thème rouge/noir/blanc, BibLaTeX)

## Commandes

Aucune commande de build n'est configurée. Pour compiler le rapport depuis ce dossier :

```bash
latexmk -pdf main.tex
```

Les scripts SQL s'exécutent depuis la racine du projet (voir `../README.md`).
