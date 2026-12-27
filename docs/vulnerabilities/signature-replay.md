# Fiche de vulnérabilité – Signature Replay

- **Responsable :** E4
- **Relecteur :** E5
- **Contrat vulnérable :** ReplayRegistry.sol
- **Contrat corrigé :** SecureSignedRegistry.sol
- **Commit testé :** e3b1cd3 (version vulnérable), 38eb9e4 (version corrigée)

## 1. Description
Le contrat donne des points à un compte quand il reçoit une signature valide d'Alice. La même signature peut être utilisée plusieurs fois.

## 2. Préconditions
- Alice a signé au moins une autorisation.
- L'attaquant possède cette signature.
- L'attaquant n'a pas besoin de la clé privée d'Alice.

## 3. Cause racine
Dans `claimPoints` (ligne 33), les points sont ajoutés sans enregistrer que la signature a été utilisée. Le contrat vérifie qui a signé, mais pas si la signature a déjà servi.

Il manque aussi une deadline et un domaine EIP-712.

## 4. Impact
Bob obtient 200 points alors qu'Alice en a autorisé 100. Il peut répéter l'opération autant de fois qu'il le souhaite. Si les points représentaient des fonds, le contrat pourrait être vidé.

## 5. Sévérité
- **Niveau :** Élevée
- **Justification :** l'attaque est simple, répétable et contourne la limite autorisée par Alice. Les points de ce laboratoire n'ont pas de valeur réelle.

## 6. Preuve
- **Test :** test_Exploit_SameSignatureUsedTwice
- **Commande :** `forge test --match-path 'test/exploit/*.t.sol' -vv`
- **Résultat observé :** 3 tests réussis, 0 échec. Bob passe de 0 à 100, puis à 200 points avec la même signature.
- **Sortie complète :** blockchain/reports/E4/test-results/replay-exploit.txt

## 7. Correction
- **Contrat corrigé :** SecureSignedRegistry.sol
- **Nonce :** chaque signature ne fonctionne qu'une fois. C'est la protection principale.
- **Deadline :** une signature expirée est refusée.
- **EIP-712 :** la signature est liée à un seul contrat et à une seule blockchain.

## 8. Validation après correction
- **Commit testé :** 38eb9e4
- **Commande :** `forge test -vv`
- **Résultat observé :** 12 tests réussis, 0 échec (3 d'exploitation et 9 de régression).
- **Attaque bloquée :** le rejeu est refusé avec « Nonce invalide » et Bob garde 100 points.
- **Usage normal :** une nouvelle signature d'Alice est toujours acceptée.
- **Sortie complète :** blockchain/reports/E4/test-results/replay-regression.txt
- **Fuzzing :** 5 tests réussis, 256 essais chacun.
- **Invariants :** 3 invariants respectés sur 4096 appels, aucun rejeu réussi.
- **Autre contrat et autre blockchain :** signature refusée (test_OtherContract_IsRejected et test_OtherChain_IsRejected).
- **Démo Anvil :** 200 points sur le contrat vulnérable, 100 sur le corrigé (blockchain/reports/E4/test-results/replay-demo-anvil.txt).
- **Suite complète :** 18 tests réussis, 0 échec (blockchain/reports/E4/test-results/replay-fuzz-invariant.txt).

## 9. Limites
- Les tests sont exécutés localement avec des clés fictives.
- Le test d'exploitation montre le rejeu sur le même contrat. Le rejeu vers un autre contrat ou une autre blockchain est testé seulement sur la version corrigée, où il est refusé.
- Si la clé privée d'Alice est volée, le nonce ne protège pas : le voleur peut signer de nouveaux messages.
- Les signatures d'un même compte doivent être utilisées dans l'ordre des nonces.
