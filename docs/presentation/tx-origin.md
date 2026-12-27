# Soutenance : partie E3, tx.origin, Slither et tests avancés

## Avant de passer
Depuis la racine EtherShield (les bibliothèques sont déjà incluses) :
```bash
bash scripts/test-tx-origin.sh all
bash scripts/demo-tx-origin.sh
```

## Schéma à dessiner
```
VULNÉRABLE  Owner ──signe──> Intermédiaire ──appelle──> Wallet   tx.origin  = Owner          → accepté
CORRIGÉ     Owner ──signe──> Intermédiaire ──appelle──> Wallet   msg.sender = Intermédiaire  → refusé
```

## Déroulé
| Étape | Montrer | Dire |
|---|---|---|
| 1. Contexte | `TxOriginWallet.sol` | « Ce wallet ne doit obéir qu'à son owner. » |
| 2. Faille | la ligne `tx.origin != owner` | « On vérifie qui a signé la transaction, pas qui appelle le wallet. » |
| 3. Preuve | `test-tx-origin.sh exploit` | « L'owner croit réclamer une récompense. Le wallet passe de 10 ETH à 0. » |
| 4. Slither | `slither-vulnerable.txt` | « Slither détecte `tx-origin`. Nous avons 4 alertes, chacune examinée. » |
| 5. Correction | `SecureOwnerRegistry.sol` | « `onlyOwner` vérifie `msg.sender`, donc l'appelant direct. » |
| 6. Démo Anvil | `demo-tx-origin.sh` | « Même piège : refusé. L'owner en direct fonctionne toujours. » |
| 7. Nouvel audit | `slither-fixed.txt` | « Il reste 2 alertes, sans rapport avec la faille, et nous expliquons pourquoi. » |
| 8. Tests avancés | sorties fuzz, invariant, mutation | « Si on remet `tx.origin`, ces tests échouent. » |

**Plan B** si la démo échoue : montrer les sorties enregistrées dans `blockchain/reports/`, en précisant que ce sont des enregistrements.

## Questions probables
**Quelle est la différence entre `tx.origin` et `msg.sender` ?** `tx.origin` est le signataire de la transaction. `msg.sender` est l'appelant direct, donc parfois un contrat.

**L'attaquant peut-il agir seul ?** Non, il doit amener l'owner à appeler son contrat. Un test le vérifie.

**Pourquoi reste-t-il 2 alertes après la correction ?** L'une concerne une erreur possible de l'owner, l'autre un appel `call` volontaire dont le résultat est vérifié.

**Pourquoi Slither voit-il cette faille mais pas celle d'Access Control ?** `tx.origin` est un motif visible dans le code. Une vérification oubliée est une règle métier que l'outil ne connaît pas.

**À quoi sert `Ownable2Step` ?** Le nouvel owner doit accepter. On évite de donner le contrat à une mauvaise adresse.

**Fuzz ou invariant ?** Le fuzz varie les entrées d'un test. L'invariant vérifie une propriété après des séquences aléatoires d'appels.
