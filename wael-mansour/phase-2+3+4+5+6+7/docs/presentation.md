# Phase 7 - Démonstration et présentation (E5)

## Exposé (environ 4 minutes)
1. Front-running : Alice envoie le code, Mallory le copie et est exécuté en premier.
2. Correction : commit-reveal. L'engagement est lié à l'adresse du joueur.
3. DoS : un destinataire refuse l'ETH, donc `payAll` échoue pour tout le monde.
4. Correction : paiements par retrait. Chacun retire seul.
5. Slither : a trouvé l'appel dans la boucle, n'a pas signalé le défaut d'ordre.
6. Limites : voir `docs/fixes.md`.

## Démonstration : tests (depuis le dernier dossier de phase)
    forge test --match-path "test/exploit/*.t.sol" -vv
    forge test --match-path "test/regression/*.t.sol" -vv

## Démonstration : attaque DoS sur Anvil
Un seul terminal, depuis le dernier dossier de phase (le script démarre et arrête Anvil) :

    bash scripts/demo-anvil.sh
