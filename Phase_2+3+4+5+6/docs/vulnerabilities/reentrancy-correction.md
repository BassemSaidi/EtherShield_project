# Correction : Reentrancy

**Regle de securite :** personne ne retire plus que son credit, meme en rappelant le contrat.

| | ReentrancyVault | SecureVault |
|---|---|---|
| Ordre | appel puis remise a zero | remise a zero puis appel |
| Verrou | aucun | nonReentrant |
| Mise 1 ETH par l'attaquant | recoit 11 ETH | recoit 1 ETH |

CEI corrige la cause racine ; le verrou est une defense supplementaire.
Limite : le verrou protege ce contrat, pas des interactions entre plusieurs contrats.

## Resultats observes (a remplir)
- Commande : `forge test --match-path test/regression/SecureVault.t.sol -vv`
- Sortie :
- Alertes Slither restantes :
- Relecteur (E2) :
