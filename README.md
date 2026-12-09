# Git, mettre en œuvre le contrôle de versions : 8 et 9 décembre 2026

Formateur : Matthieu Falce, matthieu@falce.net

Page de la formation (horaires, ressources) : https://matthieu-falce.notion.site/Orsys-GIT-8-9-d-cembre-2026-42cfd641a6368170acecc4015428bf02

Ce dossier est mis à jour pendant les deux jours : ce que je tape en cours arrive dans `tape_en_cours/`, les corrections des travaux pratiques sont dans `corrections/`.

Pour le récupérer avec Git : `git clone https://github.com/oh-ce-cours/git-08-12-26.git`, puis `git pull` pour les nouveautés.

Sans Git : bouton Code › Download ZIP, à refaire pour récupérer les nouveautés.

1. Cliquez sur le bouton vert **Code**, en haut à droite de la liste des fichiers.

   ![Le bouton vert Code](medias/telecharger_1_bouton_code.png)

2. Cliquez sur **Download ZIP**, en bas du menu.

   ![Download ZIP, en bas du menu](medias/telecharger_2_download_zip.png)


## Stagiaires

Feuilles d'émargement : à signer chaque demi-journée.

Validation des acquis : au début de la formation. Évaluations : à la fin de la formation.

**Lien participants : https://docadmin.orsys.fr/, mot de passe : PT6tSnkyk**

## Contenu

| Fichier | Quoi |
|---|---|
| `support_cours.pdf` | le support de cours, une diapositive par page, liens cliquables |
| `support_cours_2_par_page.pdf` | le même, deux diapositives par page A4, pour imprimer ou annoter |
| `travaux_pratiques.pdf` | le cahier de travaux pratiques (TP 0 à 8) |
| `tp/creer_depot_specs.sh` | crée le dépôt d'exercice des TP 6 et 8 |
| `tp/creer_depot_reparer.sh` | crée le dépôt du TP 4 (« J'ai cassé mon dépôt, je répare ») |
| `tp/creer_depot_partage.sh` | TP 7 sans GitHub : un « serveur » Git dans un dossier et deux postes |
| `tp/depot_commun/` | le contenu de départ du dépôt commun du TP 7 |
| `tape_en_cours/` | ce que je tape pendant la formation |

Les scripts se lancent dans Git Bash, depuis le dossier `tp/`. Sans argument, ils créent leur dépôt dans `~/formation-git-8-decembre-2026/`. Par exemple :

```bash
cd tp
bash creer_depot_specs.sh ~/formation-git-8-decembre-2026/specs-flux
```

Créez les dépôts d'exercice dans `~/formation-git-8-decembre-2026/`, **pas dans ce dossier** : ce dossier est lui-même un dépôt Git si vous l'avez cloné, et les scripts refusent de créer un dépôt à l'intérieur d'un autre.

Ils marchent sans Internet et ne modifient pas votre configuration Git. Toutes les données des exercices sont fictives.

## Le programme

- Jour 1 : pourquoi versionner, Git et SVN, installation et configuration, premiers commits, les trois zones, annuler une modification
- Jour 2 : les branches et les fusions, les conflits, le travail à plusieurs sur GitHub (pull requests, relecture), les outils autour de Git

## Pour aller plus loin

- le livre Pro Git, en français : https://git-scm.com/book/fr/v2
- l'antisèche Git de GitHub, en français : https://training.github.com/downloads/fr/github-git-cheat-sheet/
- réparer une erreur courante : https://ohshitgit.com/fr
