# Access Control : modification non autorisée

| | |
|---|---|
| Contrat | `blockchain/src/vulnerable/AccessControlRegistry.sol` |
| Fonction | `setCriticalParameter(uint256)` |
| Classe | CWE-862, Missing Authorization |
| Sévérité | **Élevée** (dans le contexte du laboratoire) |
| Propriétaire / relecteur | E2 / E3 (revue à faire) |

## Description
Le registre protège `criticalParameter`, que seuls les editors nommés par l'admin doivent modifier. La gestion des editors est protégée, mais la fonction qui écrit la valeur ne consulte jamais la liste des editors.

## Préconditions
Aucun privilège. Il suffit de pouvoir envoyer une transaction au contrat sur le réseau local.

## Cause racine
```solidity
function setCriticalParameter(uint256 newValue) external {
    uint256 oldValue = criticalParameter;
    criticalParameter = newValue; // aucune vérification de isEditor[msg.sender]
```
Le rôle existe dans le stockage, mais il n'est **pas appliqué**. `external` indique d'où vient l'appel, pas qui a le droit d'appeler.

## Preuve
`bash scripts/test-access-control.sh exploit`
Sortie brute : `blockchain/reports/E2/test-results/access-control-exploit.txt`

| Test | Ce que les assertions prouvent |
|---|---|
| `testExploit_UnauthorizedAccountChangesSetting` | L'attaquant n'est ni admin ni editor ; la valeur passe de 100 à 9999 et il n'a toujours aucun rôle. |
| `testExploit_RevokedEditorStillChangesSetting` | Un editor révoqué écrit encore : la révocation n'a aucun effet. |
| `test_Baseline_AttackerCannotGrantRole` | `setEditor` est bien protégée : la faille se limite à `setCriticalParameter`. |
| `test_Baseline_EditorChangesSetting` | L'usage normal fonctionne. |

Ici, un test d'exploitation qui passe signifie que **la faille est démontrée**.

## Impact
Perte d'intégrité : n'importe quel compte choisit la valeur du paramètre, autant de fois qu'il le veut. Aucun vol de fonds n'est démontré, car ce contrat n'en détient pas.

## Justification de la sévérité
Élevée : aucun privilège requis, une seule transaction, contrôle total de la donnée protégée. Pas « critique », car l'impact démontré se limite à cette donnée.

## Limites
La preuve porte sur ce contrat de laboratoire. Dans un vrai système, l'impact dépendrait de l'usage du paramètre.

## Audit Slither
Slither 0.11.6 ne signale **aucune alerte** sur ce contrat : il ne peut pas deviner qu'une fonction devait être réservée. La faille est confirmée par la revue humaine, le tableau `vars-and-auth` et les tests. Détails : `docs/audit/access-control-findings.md`.

## Correction
`blockchain/src/fixed/SecureRoleRegistry.sol`

**Règle préservée :** seul un compte possédant `EDITOR_ROLE` au moment de l'appel modifie `criticalParameter`.

| | Vulnérable | Corrigé |
|---|---|---|
| Écriture | `external` | `external onlyRole(EDITOR_ROLE)` |
| Compte sans rôle | accepté | `AccessControlUnauthorizedAccount` |
| Editor révoqué | accepté | refusé |
| Admin | peut écrire (comme tout le monde) | doit d'abord recevoir `EDITOR_ROLE` |

C'est `onlyRole` sur la fonction sensible qui corrige la faille. Importer OpenZeppelin sans ce modificateur ne corrigerait rien.

## Validation après correction
`bash scripts/test-access-control.sh regression` (sortie dans `blockchain/reports/E2/test-results/access-control-regression.txt`)

- `testRegression_UnauthorizedAccountRejected` : même attaque, refusée ; la valeur reste 100.
- `testRegression_RevokedRoleCannotEdit` : la révocation est effective.
- `testRegression_EditorCanEdit` : l'usage légitime fonctionne toujours.
- Autres tests : l'attaquant et l'editor ne peuvent pas attribuer de rôle, l'admin n'est pas editor par défaut, un admin nul est refusé.

## Risques résiduels
- Un admin compromis peut nommer des editors. En production : multisig et délai (timelock).
- Si l'unique admin renonce à son rôle, plus personne ne peut gérer les editors.
- Un editor légitime peut écrire n'importe quelle valeur : aucune borne n'est spécifiée.

## Fuzzing et invariants
| Suite | Propriété |
|---|---|
| `testFuzz_AccountWithoutRoleCannotEdit` | Aucun compte aléatoire sans rôle ne modifie la valeur. |
| `testFuzz_GrantThenRevoke`, `testFuzz_GrantRevokeSequence` | L'accès suit toujours la dernière décision de l'admin. |
| `testFuzz_NonAdminCannotGrant` | Seul l'admin attribue un rôle. |
| `invariant_OnlyEditorsChangeParameter` | Après toute séquence, la valeur est la dernière écrite par un editor. |
| `invariant_EditorsAreNeverBlocked` | Un editor légitime n'est jamais refusé. |
| `invariant_RolesMatchAdminDecisions` | Les rôles correspondent aux décisions de l'admin. |

Paramètres : 256 exécutions par test fuzz ; invariants avec 128 séquences de 32 appels (4096 appels).

**Contrôle des tests :** `docs/historique/E2/scripts/mutation-access-control.sh` (archive) retire `onlyRole` dans une copie temporaire. Les trois suites échouent alors, ce qui montre qu'elles détectent réellement la faille.

**Limite :** le fuzzing explore beaucoup de cas mais ne constitue pas une preuve formelle.
