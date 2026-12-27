# Audit – Signature Replay (E4)

- **Outil :** Slither 0.11.6
- **Contrat analysé :** ReplayRegistry.sol
- **Commit audité :** e3b1cd3
- **Commande :** `python -m slither . --filter-paths "lib|test"`
- **Sortie brute :** blockchain/reports/E4/slither-replay-vulnerable.txt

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
- **Correction :** nonce, deadline et domaine EIP-712
- **Validation :** corrigé dans SecureSignedRegistry.sol (38eb9e4), rejeu refusé par test_Replay_IsRejected

## 3. Analyse de la version corrigée
- **Contrat analysé :** SecureSignedRegistry.sol
- **Commit audité :** 38eb9e4
- **Commande :** `python -m slither . --filter-paths "lib|test|src/vulnerable"`
- **Résultat :** 1 alerte
- **Sortie brute :** blockchain/reports/E4/slither-replay-fixed.txt

### Alerte SR-02 – timestamp
- **Emplacement :** SecureSignedRegistry.sol, fonction claimPoints
- **Sévérité :** Information
- **Statut :** Faux positif
- **Justification :** la deadline doit utiliser l'heure du bloc. Un léger décalage a peu d'effet, et le nonce bloque le rejeu dans tous les cas.

## 4. Limites
Cette analyse couvre uniquement le module Signature Replay. Les six modules sont réunis dans docs/audit-findings.md.
