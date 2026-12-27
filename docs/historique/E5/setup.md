# Phase 1 - Mise en place (E5 : Wael Mansour)

## Outils
Git, Git Bash (Windows) et Foundry (forge, anvil, cast).

## Commandes
Depuis un dossier de phase (phase-2+3 ou suivant) :

    forge build
    forge test -vv

## CI
`.github/workflows/tests.yml` (à la racine du dépôt) exécute les deux commandes à chaque push et pull request.

Mise à jour : la branche `feature/ci-all-modules` étend la CI à tous les projets Foundry du dépôt.

## Règles des pull requests
Chaque pull request indique : l'objectif, les fichiers modifiés, la commande de test exécutée,
le résultat exact, les limites connues et le nom du relecteur. Aucune clé, aucun secret, aucun fichier `.env`.
