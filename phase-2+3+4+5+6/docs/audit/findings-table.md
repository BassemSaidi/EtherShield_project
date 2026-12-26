# Tableau des findings Slither (piloté par E3)

Outil : Slither 0.11.6 (102 détecteurs), solc 0.8.28.
Méthode : `scripts/audit-slither.sh` copie `src/vulnerable` **ou** `src/fixed` dans un projet temporaire. Les deux familles sont donc analysées séparément.
Rapports bruts : `blockchain/reports/slither-vulnerable.txt` et `slither-fixed.txt` (commit et SHA-256 en en-tête).

> **Périmètre actuel : tx.origin uniquement.** Relancer le script quand les six modules sont dans le dépôt, puis compléter ce tableau.

## Module tx.origin, version vulnérable : 4 résultats
| ID | Détecteur | Emplacement | Sévérité retenue | Statut |
|---|---|---|---|---|
| ES-TXO-001 | `tx-origin` | `TxOriginWallet.sol:25` | Élevée | **Confirmé** par le test d'exploitation |
| ES-TXO-002 | `arbitrary-send-eth` | `TxOriginWallet.sol:27` | Élevée | **Confirmé** : conséquence de ES-TXO-001, même cause racine |
| ES-TXO-003 | `missing-zero-check` | `TxOriginWallet.sol:24` | Faible | Confirmé, risque accepté |
| ES-TXO-004 | `low-level-calls` | `TxOriginWallet.sol:27` | Information | Non applicable : usage volontaire |

**ES-TXO-001 et 002.** Cause : l'autorisation repose sur `tx.origin`. Impact : un intermédiaire vide le wallet (10 ETH → 0). Recommandation : vérifier `msg.sender`.

**ES-TXO-003.** Un transfert vers l'adresse zéro perdrait les fonds. Seule une erreur de l'owner peut le provoquer ; aucun attaquant n'y gagne.

**ES-TXO-004.** `call` est la manière recommandée d'envoyer des ETH. Le résultat `success` est vérifié, et un échec annule la transaction.

## Module tx.origin, version corrigée : 2 résultats
| ID | Vulnérable | Corrigé | Validation |
|---|---|---|---|
| ES-TXO-001 | présent | **absent** | `testRegression_OnlyDirectAuthorizedCallerCanExecute` |
| ES-TXO-002 | présent | **absent** | même test ; `onlyOwner` visible dans le tableau `modifiers` |
| ES-TXO-003 | présent | présent (`SecureOwnerRegistry.sol:22`) | risque accepté et documenté |
| ES-TXO-004 | présent | présent (`SecureOwnerRegistry.sol:24`) | usage volontaire, retour vérifié |

Deux alertes restantes ne signifient pas que la correction a échoué : elles ne concernent pas `tx.origin`.

## Autres modules (à compléter après l'analyse commune)
| Module | Propriétaire | Findings | Statut |
|---|---|---|---|
| Reentrancy | E1 | | à analyser |
| Access Control | E2 | | à analyser. Slither n'a pas de règle métier : une autorisation manquante peut ne produire aucune alerte. Lire aussi `vars-and-auth`. |
| Signature Replay | E4 | | à analyser |
| Front-running / MEV | E5 | | à analyser |
| DoS | E5 | | à analyser |

## Limites
Slither cherche des motifs connus. Une alerte n'est pas une preuve d'exploitation, et l'absence d'alerte n'est pas une preuve de sécurité.
