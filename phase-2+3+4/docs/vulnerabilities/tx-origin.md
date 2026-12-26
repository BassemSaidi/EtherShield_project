# tx.origin : authentification fragile

| | |
|---|---|
| Contrat | `blockchain/src/vulnerable/TxOriginWallet.sol` |
| Fonction | `transferFunds(address,uint256)` |
| Classe | SWC-115, Authorization through tx.origin |
| Sévérité | **Élevée** (dans le contexte du laboratoire) |
| Propriétaire / relecteur | E3 / E4 (revue à faire) |

## Description
Le wallet autorise un transfert si `tx.origin` est l'owner. Or `tx.origin` reste l'owner même quand c'est un autre contrat qui appelle le wallet.

## Préconditions
1. Le wallet contient des fonds.
2. L'owner appelle un contrat contrôlé par l'attaquant. **Sans cette action de l'owner, l'attaque échoue.**

## Cause racine
```solidity
if (tx.origin != owner) revert NotOwner(tx.origin); // msg.sender n'est jamais vérifié
```
Hypothèse fausse : « si l'owner a signé la transaction, il a voulu ce transfert ».

## Preuve
`bash scripts/test-tx-origin.sh exploit`
Sortie brute : `blockchain/reports/test-results/tx-origin-exploit.txt`

| Test | Ce que les assertions prouvent |
|---|---|
| `testExploit_TxOrigin_IntermediateContractBypassesIntendedCallerCheck` | L'appelant direct est l'intermédiaire (vérifié par l'événement), et pourtant le wallet passe de 10 ETH à 0 et l'attaquant de 0 à 10 ETH. |
| `test_Baseline_AttackerAloneIsRejected` | L'attaquant seul est refusé : l'attaque dépend bien de la transaction de l'owner. |
| `test_Baseline_OwnerTransfersDirectly` | L'usage normal fonctionne. |

Ici, un test d'exploitation qui passe signifie que **la faille est démontrée**.

## Impact
Perte de tous les fonds (fictifs) du wallet en une transaction.

## Justification de la sévérité
Élevée : perte totale des fonds. Pas « critique », car il faut d'abord tromper l'owner.

## Limites
Le test simule la tromperie ; il ne mesure pas la probabilité qu'un owner réel tombe dans le piège.

## Audit Slither
Slither 0.11.6 signale la faille avec le détecteur `tx-origin`, et sa conséquence avec `arbitrary-send-eth`. Détails : `docs/audit/findings-table.md`.
