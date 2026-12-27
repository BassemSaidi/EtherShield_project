# Findings Access Control (contribution E2 à `docs/audit-findings.md`)

Outil : Slither 0.11.6, solc 0.8.28. Chaque version est analysée seule, dans un projet temporaire (archive `docs/historique/E2/scripts/audit-access-control.sh`).
Commit et SHA-256 audités : en-tête de chaque rapport brut dans `blockchain/reports/E2/`.

## Résultat brut, version vulnérable
`slither . --filter-paths lib/` : 1 contrat, 102 détecteurs, **0 résultat**.

**Zéro alerte ne veut pas dire « sûr ».** Slither cherche des motifs de code connus. Il ignore que la spécification réserve cette fonction aux editors. C'est un **faux négatif**, compensé par la revue humaine et le tableau `vars-and-auth` :

| Fonction | Écrit | Condition sur `msg.sender` |
|---|---|---|
| `setEditor` | `isEditor` | `msg.sender != admin` |
| `setCriticalParameter` | `criticalParameter` | **aucune** |

## ES-AC-001
| Champ | Contenu |
|---|---|
| Source | Revue humaine + `slither --print vars-and-auth` (pas un détecteur Slither) |
| Emplacement | `src/vulnerable/AccessControlRegistry.sol:32`, `setCriticalParameter` |
| Sévérité | Élevée : aucun privilège requis, contrôle total de la donnée protégée |
| Statut | **Confirmé** par `testExploit_UnauthorizedAccountChangesSetting` |
| Cause racine | `isEditor[msg.sender]` n'est jamais vérifié |
| Impact | Tout compte modifie le paramètre (100 → 9999 dans le test) |
| Correction | Exiger un rôle explicite sur la fonction |
| Validation | `testRegression_UnauthorizedAccountRejected` et `testRegression_RevokedRoleCannotEdit` passent ; nouvelle analyse ci-dessous |

## Résultat brut, version corrigée
`slither . --filter-paths lib/` : 6 contrats (OpenZeppelin compris), 102 détecteurs, **0 résultat**.

Les deux versions donnent 0 alerte : **Slither seul ne prouve donc pas la correction**. Ce sont les tests de régression qui la prouvent.

`vars-and-auth` affiche aussi une condition vide pour la version corrigée, car OpenZeppelin lit l'appelant via `_msgSender()`. Il faut lire le tableau `modifiers`, où `setCriticalParameter` porte bien `onlyRole`.

## Faux positifs
Aucun : Slither n'a produit aucune alerte sur ce périmètre.

## Limites
Seul le module E2 est couvert. Les risques résiduels (admin compromis, perte de l'admin, absence de borne) figurent dans la fiche du module.
