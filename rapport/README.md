# ⚽ GlobalFoot — Rapport

## Présentation

Ce dossier contient le **rapport LaTeX** du projet **GlobalFoot** : un modèle de données de gestion de football professionnel implémenté en **Oracle Objet-relationnel (SQL3)**.

Réalisé dans le cadre du **Mastère Professionnel M1 MDLNT** (Développement Logiciel et Nouvelles Technologies) à l'**ISI - Institut Supérieur d'Informatique, Université Tunis El Manar**.

**Auteur :** NEFZI Iyed  
**Emails :** nefziiyed0@gmail.com | nefzi.iyed@etudiant-isi.utm.tn

## 📁 Contenu

- `main.tex` — point d'entrée du rapport
- `chapitres/` — chapitres du rapport
- `figures/` — figures et diagrammes exportés
- `theme.sty`, `capa.tex`, `resumo.tex`, `annexes.tex`, `references.bib` — ressources LaTeX

## 🔗 Ressources liées

- Scripts SQL (canonique) : [`../sql/`](../sql/)
- Diagrammes PlantUML (source) : [`../diagrams/sources/`](../diagrams/sources/)
- Documentation : [`../docs/`](../docs/)

## 🚀 Déploiement rapide (Oracle)

Les scripts SQL sont centralisés dans `../sql/`. Exécution depuis la racine du projet :

```sql
@sql/01_create_user_globalfoot.sql
@sql/02_creation_types_tables_contraintes_ref.sql
@sql/03_createclass.sql
@sql/04_triggers.sql
@sql/insert_data/00_run_all_insert.sql
@sql/12_insert_update_delete.sql
@sql/00_verify_conformity.sql
```

## 📄 Compilation

Compiler `main.tex` avec une chaîne LaTeX standard (par exemple `latexmk -pdf main.tex`) depuis ce dossier.
