#!/usr/bin/env bash
# Crée le dépôt d'exercice « specs-flux » : une base de connaissance de flux
# (spécifications en Markdown + scripts SQL), avec 3 mois d'historique et 3 auteurs.
#
# Utilisation (Git Bash sous Windows, ou tout terminal Linux / macOS) :
#     bash creer_depot_specs.sh                 # crée ~/formation-git-8-decembre-2026/specs-flux
#     bash creer_depot_specs.sh ~/formation-git-8-decembre-2026/specs-flux
#
# - fonctionne sans Internet et sans droits administrateur ;
# - ne modifie pas votre configuration git (les auteurs sont fixés commit par commit) ;
# - les dates sont fixées : les hashs des commits sont les mêmes sur tous les postes ;
# - pour recommencer à zéro : supprimer le dossier et relancer le script.
#
# Toutes les données sont fictives.

set -euo pipefail

CIBLE="${1:-$HOME/formation-git-8-decembre-2026/specs-flux}"

# refuse de créer le dépôt d'exercice à l'intérieur d'un autre dépôt Git
# (par exemple dans le dossier du cours cloné) : on aurait un dépôt dans un dépôt
verifier_hors_depot() {
    local parent
    parent="$(dirname "$1")"
    mkdir -p "$parent"
    if git -C "$parent" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
        echo "$1 serait dans le dépôt Git $(git -C "$parent" rev-parse --show-toplevel)." >&2
        echo "Choisissez un dossier en dehors, par exemple dans ~/formation-git-8-decembre-2026/." >&2
        exit 1
    fi
}
verifier_hors_depot "$CIBLE"

if [ -e "$CIBLE" ] && [ -n "$(ls -A "$CIBLE" 2>/dev/null)" ]; then
    echo "Le dossier $CIBLE existe déjà et n'est pas vide : supprimez-le ou choisissez un autre nom." >&2
    exit 1
fi

mkdir -p "$CIBLE"
cd "$CIBLE"
git init -q -b main 2>/dev/null || { git init -q; git symbolic-ref HEAD refs/heads/main; }
# réglages propres à ce dépôt, pour un résultat identique quel que soit le poste
git config core.autocrlf false
git config commit.gpgsign false

# commit AUTEUR DATE MESSAGE : commite tout ce qui est modifié, avec un auteur et une date fixés
commit() {
    local auteur="$1" date="$2" message="$3"
    local nom email
    case "$auteur" in
        nadia)  nom="Nadia Benhamou";   email="nadia.benhamou@example.org" ;;
        julien) nom="Julien Carpentier"; email="julien.carpentier@example.org" ;;
        sophie) nom="Sophie Vandamme";  email="sophie.vandamme@example.org" ;;
    esac
    git add -A
    GIT_AUTHOR_NAME="$nom" GIT_AUTHOR_EMAIL="$email" GIT_AUTHOR_DATE="$date" \
    GIT_COMMITTER_NAME="$nom" GIT_COMMITTER_EMAIL="$email" GIT_COMMITTER_DATE="$date" \
        git commit -q -m "$message"
}

mkdir -p flux scripts

# ---------------------------------------------------------------- 1
cat > README.md <<'EOF'
# Base de connaissance des flux

Spécifications des flux d'échange de données avec nos clients et partenaires.

- une fiche par flux, dans le dossier `flux/` ;
- les scripts SQL livrés avec les évolutions, dans `scripts/` (un fichier par script, préfixé par la date) ;
- le vocabulaire commun, dans `glossaire.md`.

Toute modification passe par une branche et une relecture.
EOF
cat > glossaire.md <<'EOF'
# Glossaire

- **Créance** : somme due par un débiteur à un créancier.
- **Créancié** : client qui nous confie le recouvrement de ses créances.
- **Dossier** : ensemble des créances d'un même débiteur pour un même créancier.
EOF
commit nadia "2026-09-07T09:12:00+02:00" "Création de la base de connaissance des flux"

# ---------------------------------------------------------------- 2
cat > flux/import-creances.md <<'EOF'
# Flux : import des créances

## Résumé

| Élément    | Valeur                                   |
|------------|------------------------------------------|
| Sens       | client vers nous                         |
| Format     | CSV, séparateur `;`, encodage UTF-8      |
| Fréquence  | quotidienne, dépôt avant 6 h             |
| Dépôt      | SFTP, dossier `/entrant/creances/`       |

## Champs

| Champ            | Type        | Obligatoire | Exemple        |
|------------------|-------------|-------------|----------------|
| numero_dossier   | texte (12)  | oui         | CR2026004512   |
| id_debiteur      | texte (10)  | oui         | D000187345     |
| montant          | décimal     | oui         | 1250.40        |
| date_echeance    | AAAA-MM-JJ  | oui         | 2026-08-31     |
| motif            | texte (80)  | non         | Facture 2026-118 |

## Contrôles

- le fichier est rejeté s'il est vide ;
- une ligne est rejetée si un champ obligatoire est absent ;
- les lignes rejetées sont renvoyées au client dans un fichier `rejets_AAAAMMJJ.csv`.
EOF
commit nadia "2026-09-08T14:30:00+02:00" "Spec du flux d'import des créances"

# ---------------------------------------------------------------- 3
cat > flux/relances.md <<'EOF'
# Flux : relances amiables

## Principe

Après l'import d'une créance, le débiteur reçoit des relances jusqu'au paiement
ou jusqu'au passage en phase judiciaire.

## Calendrier

- Délai avant première relance : 10 jours
- Délai entre deux relances : 7 jours
- Nombre maximal de relances : 4

## Canaux

1. courrier
2. e-mail, si l'adresse est connue

## Sortie

Fichier `relances_AAAAMMJJ.csv` envoyé chaque soir au prestataire d'impression.
EOF
commit julien "2026-09-15T10:05:00+02:00" "Spec du flux des relances amiables"

# ---------------------------------------------------------------- 4
cat > scripts/2026-09-22_statut_litige.sql <<'EOF'
-- Ajout du statut LITIGE : le débiteur conteste la créance, les relances sont suspendues.
INSERT INTO ref_statut_dossier (code, libelle, suspend_relances)
VALUES ('LITIGE', 'Créance contestée par le débiteur', 1);
EOF
commit julien "2026-09-22T16:40:00+02:00" "Script SQL : ajout du statut LITIGE"

# ---------------------------------------------------------------- 5
cat > flux/import-creances.md <<'EOF'
# Flux : import des créances

## Résumé

| Élément    | Valeur                                   |
|------------|------------------------------------------|
| Sens       | client vers nous                         |
| Format     | CSV, séparateur `;`, encodage UTF-8      |
| Fréquence  | quotidienne, dépôt avant 6 h             |
| Dépôt      | SFTP, dossier `/entrant/creances/`       |

## Champs

| Champ            | Type        | Obligatoire | Exemple        |
|------------------|-------------|-------------|----------------|
| numero_dossier   | texte (12)  | oui         | CR2026004512   |
| id_debiteur      | texte (10)  | oui         | D000187345     |
| montant          | décimal     | oui         | 1250.40        |
| date_echeance    | AAAA-MM-JJ  | oui         | 2026-08-31     |
| motif            | texte (80)  | non         | Facture 2026-118 |

## Contrôles

- le fichier est rejeté s'il est vide ;
- une ligne est rejetée si un champ obligatoire est absent ;
- une ligne est rejetée si le montant est négatif ou nul ;
- les lignes rejetées sont renvoyées au client dans un fichier `rejets_AAAAMMJJ.csv`.
EOF
commit sophie "2026-10-01T11:20:00+02:00" "Import : rejet des montants négatifs ou nuls (FLUX-118)"

# ---------------------------------------------------------------- 6
cat > flux/retour-paiements.md <<'EOF'
# Flux : retour des paiements

## Résumé

| Élément    | Valeur                                   |
|------------|------------------------------------------|
| Sens       | nous vers le client                      |
| Format     | CSV, séparateur `;`, encodage UTF-8      |
| Fréquence  | hebdomadaire, le lundi                   |

## Champs

| Champ            | Type        | Exemple        |
|------------------|-------------|----------------|
| numero_dossier   | texte (12)  | CR2026004512   |
| date_paiement    | AAAA-MM-JJ  | 2026-10-02     |
| montant_paye     | décimal     | 300.00         |
| reste_du         | décimal     | 950.40         |
EOF
commit nadia "2026-10-06T09:45:00+02:00" "Spec du flux retour des paiements"

# ---------------------------------------------------------------- 7
cat > flux/relances.md <<'EOF'
# Flux : relances amiables

## Principe

Après l'import d'une créance, le débiteur reçoit des relances jusqu'au paiement
ou jusqu'au passage en phase judiciaire.

## Calendrier

- Délai avant première relance : 15 jours
- Délai entre deux relances : 7 jours
- Nombre maximal de relances : 4

## Canaux

1. courrier
2. e-mail, si l'adresse est connue

## Sortie

Fichier `relances_AAAAMMJJ.csv` envoyé chaque soir au prestataire d'impression.
EOF
commit julien "2026-10-14T15:10:00+02:00" "Relances : premier délai porté à 15 jours à la demande du client (FLUX-142)"

# ---------------------------------------------------------------- 8
cat >> glossaire.md <<'EOF'
- **Débiteur** : personne ou entreprise qui doit la créance.
- **Mandat** : contrat par lequel le créancier nous confie le recouvrement.
EOF
commit sophie "2026-10-20T13:55:00+02:00" "Glossaire : débiteur et mandat"
# tag annoté : son auteur est fixé lui aussi
GIT_COMMITTER_NAME="Sophie Vandamme" GIT_COMMITTER_EMAIL="sophie.vandamme@example.org" \
GIT_COMMITTER_DATE="2026-10-20T17:00:00+02:00" \
    git tag -a livraison-2026-10 -m "Livraison d'octobre 2026"

# ---------------------------------------------------------------- 9
cat > scripts/2026-11-03_canal_sms.sql <<'EOF'
-- Nouveau canal de relance : SMS (uniquement si le débiteur a donné son accord).
INSERT INTO ref_canal_relance (code, libelle, ordre)
VALUES ('SMS', 'SMS', 3);
EOF
cat > flux/relances.md <<'EOF'
# Flux : relances amiables

## Principe

Après l'import d'une créance, le débiteur reçoit des relances jusqu'au paiement
ou jusqu'au passage en phase judiciaire.

## Calendrier

- Délai avant première relance : 15 jours
- Délai entre deux relances : 7 jours
- Nombre maximal de relances : 4

## Canaux

1. courrier
2. e-mail, si l'adresse est connue
3. SMS, si le débiteur a donné son accord

## Sortie

Fichier `relances_AAAAMMJJ.csv` envoyé chaque soir au prestataire d'impression.
EOF
commit nadia "2026-11-03T10:30:00+01:00" "Relances : nouveau canal SMS (FLUX-150)"

# ---------------------------------------------------------------- 10
cat >> flux/retour-paiements.md <<'EOF'

## Contrôles

- le fichier est rejeté si la somme des `montant_paye` ne correspond pas au total
  annoncé dans le nom du fichier (`paiements_AAAAMMJJ_<total>.csv`).
EOF
commit sophie "2026-11-12T16:05:00+01:00" "Retour paiements : rejet si le total est incohérent (FLUX-157)"

git config --unset core.autocrlf

echo
echo "Dépôt créé dans : $(pwd)"
git log --oneline --decorate --graph
