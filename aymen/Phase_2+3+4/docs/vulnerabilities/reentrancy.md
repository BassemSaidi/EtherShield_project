# Fiche : Reentrancy

- **Contrat :** `blockchain/src/vulnerable/ReentrancyVault.sol`, fonction `withdraw`
- **Severite :** Critique (dans le modele du labo : tous les fonds des autres deposants peuvent etre retires).
- **Description :** `withdraw` peut etre rappelee avant que le credit soit remis a zero.
- **Cause racine :** interaction externe avant l'effet (ordre CEI non respecte).
- **Preconditions :** l'attaquant est un contrat avec un depot > 0 ; le vault detient d'autres fonds.
- **Impact :** mise de 1 ETH, 11 ETH recus, credit de la victime non couvert.
- **Preuve :** `forge test --match-path test/exploit/Reentrancy.t.sol -vv`
- **Limites :** scenario local, un seul deposant victime, fonds fictifs.

## Resultat observe (a remplir apres execution)
- Commit :
- Commande :
- Sortie Forge :
- Relecteur (E2) :
