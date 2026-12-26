# Phase 2 : tx.origin et msg.sender (E3)

| | `msg.sender` | `tx.origin` |
|---|---|---|
| Désigne | l'appelant **direct** | le compte qui a **signé la transaction** |
| Peut être un contrat | oui | non (cas habituel) |
| Change à chaque appel intermédiaire | oui | non |
| Utilisable pour autoriser | **oui** | **non** |

## Flux d'attaque
```mermaid
sequenceDiagram
    actor O as Owner
    participant I as Contrat intermédiaire
    participant W as Wallet
    O->>I: claimReward()
    Note over I: msg.sender = Owner, tx.origin = Owner
    I->>W: transferFunds(attaquant, tout)
    Note over W: msg.sender = Intermédiaire, tx.origin = Owner
    W-->>I: accepté si le wallet vérifie tx.origin
```

**Pourquoi c'est fragile :** `tx.origin` prouve que l'owner a signé *une* transaction, pas qu'il a voulu *cette* action. Il suffit de l'amener à appeler un contrat piégé.

Mini-test : `blockchain/test/learning/TxOriginVsMsgSender.t.sol` (`bash scripts/test-tx-origin.sh learning`). `vm.prank(user, user)` fixe `msg.sender` **et** `tx.origin` ; `vm.prank(user)` ne fixe que le premier.

## Scénario retenu
| Élément | Valeur |
|---|---|
| Actif | 10 ETH fictifs du wallet |
| Acteurs | `owner`, `attacker`, contrat intermédiaire |
| Règle | Seul l'owner, en appel direct, déplace les fonds |
| Impact attendu | Le wallet passe de 10 ETH à 0 |
