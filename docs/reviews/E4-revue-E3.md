# Revue croisée E4 -> E3 (tx.origin)

- **Module relu :** tx.origin, de Nidhal (E3)
- **Relecteur :** Aziz (E4)
- **Branche :** feature/e3-nidhal
- **Commit relu :** 56b6a43
- **Date des vérifications :** 26/12/2026
- **Environnement :** copie de contrôle sous Linux, Forge 1.5.1, Slither 0.11.6
- **Résultat des tests :** 17 réussis, 0 échec

## Vérifications techniques
- [x] **Contrat vulnérable :** la vérification utilise tx.origin (TxOriginWallet.sol, ligne 25).
- [x] **Attaque prouvée :** le wallet passe de 10 ETH à 0 (testExploit_TxOrigin_IntermediateContractBypassesIntendedCallerCheck).
- [x] **Attaquant seul refusé :** l'attaque a besoin du owner (test_Baseline_AttackerAloneIsRejected).
- [x] **Contrat corrigé :** la vérification utilise msg.sender avec onlyOwner.
- [x] **Même attaque refusée :** le wallet garde ses 10 ETH (testRegression_OnlyDirectAuthorizedCallerCanExecute).
- [x] **Usage normal :** le owner peut toujours transférer (testRegression_OwnerDirectCallStillWorks).
- [x] **Fuzzing et invariants :** 3 tests de fuzzing et 3 invariants réussis.
- [x] **Slither :** 4 alertes avant correction, 2 après. Les alertes tx-origin et arbitrary-send-eth ont disparu.
- [x] **Démo Anvil :** le wallet vulnérable est vidé, le wallet corrigé refuse l'attaque.
- [x] **Sécurité :** aucune clé réelle, aucun réseau public.

## Remarques
Aucune erreur trouvée dans les contrats ou les tests. Points mineurs, non bloquants :
1. Les rapports de tests et de Slither n'indiquent pas le numéro du commit.



## Avis proposé
Approuver le module.

## Validation du relecteur
- [x] J'ai lu cette revue et relancé les tests sur mon PC.
- [x] J'approuve le module.
