# Phase 6 - Fuzzing, invariant et intégration

- `testFuzz_revealOnlyInWindow` : temps, compte et sel aléatoires.
- `invariant_balanceMatchesCredits` : le solde du contrat est égal à la somme des crédits.
- La CI exécute `forge build` et `forge test` sur chaque dossier de phase.

État de l'intégration : seul le module E5 est couvert. Les cinq autres modules ne sont pas
intégrés car leur code n'était pas disponible dans le dépôt.

## Mise à jour
D'autres branches ont été publiées depuis. La branche `feature/ci-all-modules` compile et teste
tous les projets Foundry présents dans le dépôt. Les modules ne sont pas encore fusionnés.

## Résultats enregistrés
Commit testé : `0e3d5bc` (exécution sous Linux). Sorties dans `reports/test-results/` :

| Fichier | Résultat |
|---|---|
| exploit.txt | 3 réussis, 0 échec |
| regression.txt | 8 réussis, 0 échec |
| all.txt | 13 réussis, 0 échec |
| demo-anvil.txt | démonstration DoS sur Anvil (chain ID 31337) |
