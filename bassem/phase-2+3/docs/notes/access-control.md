# Phase 2 : fondamentaux Access Control (E2)

## Notions
- **`msg.sender`** : appelant *direct*. Si un utilisateur passe par un contrat, la cible voit l'adresse du contrat.
- **`owner`** : un seul compte privilégié. Simple, mais tout repose sur lui.
- **Rôles** : chaque privilège est séparé (`admin` gère les rôles, `editor` modifie la donnée).
- **Moindre privilège** : chaque compte reçoit uniquement les droits nécessaires. L'admin n'est donc pas editor par défaut.
- **Fonction critique** : toute fonction `external`/`public` qui modifie un état protégé. Sans vérification explicite, **tout le monde** peut l'appeler : `external` n'est pas une protection.

Mini-test : `blockchain/test/learning/MsgSenderRoles.t.sol`
(`bash scripts/test-access-control.sh learning`).

## Scénario retenu
| Élément | Valeur |
|---|---|
| État protégé | `criticalParameter` (valeur initiale 100) |
| Acteurs | `admin`, `editor`, `attacker` (fictifs) |
| Règle | Seul un editor nommé par l'admin modifie le paramètre |
| Attaque | `attacker`, sans rôle, appelle `setCriticalParameter(9999)` |
| Impact attendu | La valeur passe de 100 à 9999 |

## Inventaire des actions à réserver (proposition à valider en équipe)
| Module | Action | Réservée à |
|---|---|---|
| Access Control | Nommer / révoquer un editor | admin |
| Access Control | Modifier `criticalParameter` | editor |
| Reentrancy | Retirer un crédit | titulaire du crédit |
| tx.origin | Déclencher une action du wallet | owner, en appel direct |
| Signature Replay | Modifier le registre par signature | signataire autorisé, une fois par nonce |
| Front-running | Révéler un engagement | auteur de l'engagement |
| DoS | Retirer un paiement | bénéficiaire du crédit |

## Lignes pour `docs/test-matrix.md` (E3)
| Vulnérabilité | Acteur | Précondition | Action | Vulnérable | Corrigé |
|---|---|---|---|---|---|
| Access Control | attacker | aucun rôle | écrit 9999 | accepté, 100 → 9999 | refusé, reste 100 |
| Access Control | editor révoqué | rôle retiré | écrit 9999 | accepté | refusé |
| Access Control | editor | rôle actif | écrit 150 | accepté | accepté |
