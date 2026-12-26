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
Sortie brute : `blockchain/reports/test-results/access-control-exploit.txt`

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
