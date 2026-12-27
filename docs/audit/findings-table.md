# Tableau des findings Slither (piloté par E3)

Outil : Slither 0.11.6 (102 détecteurs), solc 0.8.28.
Méthode : `docs/historique/E3/scripts/audit-slither.sh` (archive) copie `src/vulnerable` **ou** `src/fixed` dans un projet temporaire. Les deux familles sont donc analysées séparément.
Rapports bruts : `blockchain/reports/E3/slither-vulnerable.txt` et `slither-fixed.txt` (commit et SHA-256 en en-tête).

> **Périmètre détaillé ici : tx.origin.** Les autres modules sont résumés plus bas ; le détail est dans `docs/audit-findings.md`.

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

## Autres modules (résumé de `docs/audit-findings.md`)
| Module | Propriétaire | Findings | Statut |
|---|---|---|---|
| Reentrancy | E1 | RE-01 (`reentrancy-eth`), RE-02 (`low-level-calls`) | RE-01 confirmé et corrigé ; RE-02 non applicable |
| Access Control | E2 | AC-01 (revue humaine, 0 alerte Slither) | AC-01 confirmé et corrigé. Slither n'a pas de règle métier : une autorisation manquante peut ne produire aucune alerte. Lire aussi `vars-and-auth`. |
| Signature Replay | E4 | SR-01 (revue humaine), SR-02 (`timestamp`) | SR-01 confirmé et corrigé ; SR-02 faux positif |
| Front-running / MEV | E5 | FR-01 (revue humaine), FR-02 (`timestamp`, 2 alertes) | FR-01 confirmé et corrigé ; FR-02 risque accepté |
| DoS | E5 | DOS-01 (`calls-loop`), DOS-02 (`reentrancy-eth`), DOS-03 (`low-level-calls`, `cache-array-length`) | DOS-01 confirmé et corrigé ; DOS-02 faux positif pour le double paiement ; DOS-03 information |

## Limites
Slither cherche des motifs connus. Une alerte n'est pas une preuve d'exploitation, et l'absence d'alerte n'est pas une preuve de sécurité.
