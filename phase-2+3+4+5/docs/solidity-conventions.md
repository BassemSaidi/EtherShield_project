# Conventions Solidity (E2)

| Sujet | Règle |
|---|---|
| Version | `pragma solidity 0.8.28;` partout, identique à `solc_version` dans `foundry.toml`. |
| Séparation | `src/vulnerable/` et `src/fixed/` ne s'importent jamais entre eux. On ne remplace jamais un contrat vulnérable par sa correction. |
| Noms | Un contrat par fichier, même nom que le fichier. Corrections préfixées par `Secure`. |
| Avertissement | Tout contrat vulnérable contient `VOLONTAIREMENT VULNÉRABLE` et la propriété violée dans son en-tête. |
| Erreurs | Erreurs personnalisées (`error NotAdmin(address caller)`), pas de chaînes dans `require`. |
| Événements | Un événement par changement d'état important, avec ancienne et nouvelle valeur. |
| Autorisation | Toujours `msg.sender` (ou `onlyRole`), jamais `tx.origin`, sauf dans le contrat vulnérable d'E3. |
| Tests | `testExploit_`, `testRegression_`, `testFuzz_`, `invariant_`. Vérifier l'état avant et après, et l'erreur exacte attendue. |
| Format | `forge fmt` avant chaque commit. |
| Dépendances | forge-std v1.18.0, OpenZeppelin v5.4.0 (épinglées dans `scripts/setup.sh`). |
