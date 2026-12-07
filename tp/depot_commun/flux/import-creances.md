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

## Contrôles

- le fichier est rejeté s'il est vide ;
- une ligne est rejetée si un champ obligatoire est absent ou si le montant est négatif ou nul.

## Contacts

- Responsable du flux : Nadia Benhamou
