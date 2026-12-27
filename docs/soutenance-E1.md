# Soutenance E1 (environ 4 minutes)

1. **Architecture** : Foundry compile et teste, Anvil simule Ethereum en local, comptes fictifs.
2. **Faille** : "Le vault envoie l'Ether avant de noter qu'il l'a envoye."
3. **Preuve** : lancer le test d'exploitation (1 ETH mis, 11 ETH recus).
4. **Slither** : montrer l'alerte reellement obtenue.
5. **Correction** : CEI puis verrou ; relancer les tests (attaquant limite a 1 ETH).
6. **Fuzz / invariant** : le solde du vault reste egal a la somme des credits.
7. **Limites** : labo local, pas un audit d'un systeme reel.

## Questions probables
- *Pourquoi Solidity 0.8 ne protege-t-il pas ?* Il detecte les depassements arithmetiques, pas l'ordre des appels. Ici le credit est mis a 0, sans soustraction.
- *Pourquoi CEI suffit-il ici ?* Au rappel, le credit vaut deja 0.
- *Pourquoi le test d'exploit "passe" ?* Il affirme que l'attaque reussit.
