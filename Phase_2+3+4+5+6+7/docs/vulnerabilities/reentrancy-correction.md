# Correction : Reentrancy

**Regle de securite :** personne ne retire plus que son credit, meme en rappelant le contrat.

| | ReentrancyVault | SecureVault |
|---|---|---|
| Ordre | appel puis remise a zero | remise a zero puis appel |
| Verrou | aucun | nonReentrant |
| Mise 1 ETH par l'attaquant | recoit 11 ETH | recoit 1 ETH |

CEI corrige la cause racine ; le verrou est une defense supplementaire.
Limite : le verrou protege ce contrat, pas des interactions entre plusieurs contrats.

## Resultats observes
- Origine des sorties : environnement de test (2026-12-25), pas le PC d'Aymen. A relancer apres le commit, puis supprimer cette ligne.
- Commit teste : COMMIT_A_REMPLIR
- Commande : `forge test --match-path test/regression/SecureVault.t.sol -vv`
- Sortie : 3 tests reussis, 0 echec (`blockchain/reports/test-results/reentrancy-regression.txt`)
  - `[PASS] test_ReentrancyIsBlocked()`
  - `[PASS] test_NormalWithdrawStillWorks()`
  - `[PASS] test_CannotWithdrawTwice()`
- Demo Anvil : vault corrige 10 ETH, attaquant 1 ETH (`blockchain/reports/test-results/reentrancy-demo-anvil.txt`)
- Alertes Slither restantes : `low-level-calls` seulement (`blockchain/reports/slither-reentrancy-fixed.txt`).
  Elle signale l'usage de `call`. C'est voulu : le retour `ok` est verifie, le credit est remis a zero avant l'appel et le verrou bloque le rappel. L'alerte `reentrancy-eth` a disparu.
- Relecteur : E2 (revue a faire)
