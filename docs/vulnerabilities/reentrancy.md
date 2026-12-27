# Fiche : Reentrancy

- **Contrat :** `blockchain/src/vulnerable/ReentrancyVault.sol`, fonction `withdraw`
- **Severite :** Critique (dans le modele du labo : tous les fonds des autres deposants peuvent etre retires).
- **Description :** `withdraw` peut etre rappelee avant que le credit soit remis a zero.
- **Cause racine :** interaction externe avant l'effet (ordre CEI non respecte).
- **Preconditions :** l'attaquant est un contrat avec un depot > 0 ; le vault detient d'autres fonds.
- **Impact :** mise de 1 ETH, 11 ETH recus, credit de la victime non couvert.
- **Preuve :** `forge test --match-path test/exploit/Reentrancy.t.sol -vv`
- **Limites :** scenario local, un seul deposant victime, fonds fictifs.

## Resultat observe
- Origine des sorties : environnement de test (2026-12-25), pas le PC d'Aymen. A relancer apres le commit, puis supprimer cette ligne.
- Commit teste : 0a1cdf0
- Versions : Forge 1.5.1, Solidity 0.8.28, forge-std v1.18.0, Slither 0.11.6
- Commande : `forge test --match-path test/exploit/Reentrancy.t.sol -vv`
- Sortie Forge : `[PASS] test_Exploit_DrainsVault()`, 1 test reussi, 0 echec (`blockchain/reports/E1/test-results/reentrancy-exploit.txt`)
- Tous les tests : `forge test -vv`, 10 reussis, 0 echec (`blockchain/reports/E1/test-results/reentrancy-all.txt`)
- Demo Anvil : vault vulnerable 0 ETH, attaquant 11 ETH (`blockchain/reports/E1/test-results/reentrancy-demo-anvil.txt`)
- Slither : `slither src/vulnerable/ReentrancyVault.sol`, 2 alertes (`blockchain/reports/E1/slither-reentrancy-vulnerable.txt`)
  - `reentrancy-eth` : confirme la faille, le credit est remis a zero (ligne 23) apres l'appel externe (ligne 20).
  - `low-level-calls` : information, le contrat utilise `call` pour envoyer l'Ether.
- Relecteur : E2 (revue a faire)
