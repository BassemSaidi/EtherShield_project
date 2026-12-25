# Audit – Signature Replay (E4)

- **Outil :** Slither 0.11.6
- **Contrat analysé :** ReplayRegistry.sol
- **Commit audité :** e3b1cd3
- **Commande :** `python -m slither . --filter-paths "lib|test"`
- **Sortie brute :** blockchain/reports/slither-replay-vulnerable.txt

## 1. Résultat de Slither
0 alerte. Cela ne prouve pas que le contrat est sûr.

La faille est un **faux négatif** : Slither ne connaît pas la règle « une signature = une seule utilisation ».

## 2. Constat SR-01 – Signature réutilisable
- **Source :** revue humaine et test Forge
- **Emplacement :** ReplayRegistry.sol, fonction claimPoints, ligne 33
- **Sévérité :** Élevée
- **Statut :** Confirmé par test_Exploit_SameSignatureUsedTwice
- **Cause racine :** la signature n'est jamais marquée comme utilisée
- **Impact :** Bob obtient 200 points au lieu de 100 et peut recommencer
- **Correction prévue :** nonce, deadline et domaine EIP-712
- **Validation :** à compléter en phase 5

## 3. Faux positifs
Aucun, car Slither n'a produit aucune alerte.

## 4. Limites
Cette analyse couvre uniquement le module Signature Replay.