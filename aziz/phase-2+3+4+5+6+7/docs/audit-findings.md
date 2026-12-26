# Audit consolidé – EtherShield

- **Outil :** Slither 0.11.6 et revue humaine
- **Consolidation :** E4
- **Relecteurs :** E2 et E5 (revue à faire)

## 1. Reentrancy (E1)
### RE-01 – Retrait réentrant
- **Emplacement :** ReentrancyVault.sol, fonction withdraw
- **Source :** test Forge ; sortie Slither en attente
- **Sévérité :** Critique
- **Statut :** Confirmé par test_Exploit_DrainsVault
- **Cause racine :** l'argent est envoyé avant la mise à zéro du crédit
- **Impact :** l'attaquant vide les fonds des autres déposants
- **Correction :** Checks-Effects-Interactions et verrou nonReentrant
- **Validation :** test_ReentrancyIsBlocked

## 2. Access Control (E2)
### AC-01 – Fonction sensible sans contrôle
- **Emplacement :** AccessControlRegistry.sol, fonction setCriticalParameter
- **Source :** revue humaine ; Slither donne 0 alerte (faux négatif)
- **Sévérité :** Élevée
- **Statut :** Confirmé par testExploit_UnauthorizedAccountChangesSetting
- **Cause racine :** le rôle de l'appelant n'est jamais vérifié
- **Impact :** n'importe quel compte change le paramètre de 100 à 9999
- **Correction :** rôle explicite sur la fonction
- **Validation :** testRegression_UnauthorizedAccountRejected

## 3. tx.origin (E3)
En attente de la branche d'E3.

## 4. Signature Replay (E4)
### SR-01 – Signature réutilisable
- **Emplacement :** ReplayRegistry.sol, fonction claimPoints
- **Source :** revue humaine ; Slither donne 0 alerte (faux négatif)
- **Sévérité :** Élevée
- **Statut :** Confirmé par test_Exploit_SameSignatureUsedTwice
- **Cause racine :** la signature n'est jamais marquée comme utilisée
- **Impact :** Bob obtient 200 points au lieu de 100
- **Correction :** nonce, deadline et domaine EIP-712
- **Validation :** test_Replay_IsRejected

### SR-02 – Alerte timestamp
- **Emplacement :** SecureSignedRegistry.sol, fonction claimPoints
- **Sévérité :** Information
- **Statut :** Faux positif, car une deadline doit utiliser l'heure du bloc

## 5. Front-running / MEV (E5)
### FR-01 – Résultat dépendant de l'ordre des transactions
- **Emplacement :** FrontRunningSale.sol
- **Source :** revue humaine ; aucune alerte Slither sur l'ordre (faux négatif)
- **Sévérité :** Moyenne (à valider par E5)
- **Statut :** Confirmé par le test d'exploitation d'E5
- **Cause racine :** la transaction est visible avant son exécution
- **Impact :** un attaquant peut passer avant la victime
- **Correction :** commit-reveal

### FR-02 – Alertes timestamp
- **Emplacement :** SecureCommitReveal.sol, fonctions commit et reveal
- **Sévérité :** Faible
- **Statut :** Risque accepté, car les phases durent une heure

## 6. Denial of Service (E5)
### DOS-01 – Un paiement refusé bloque tous les autres
- **Emplacement :** DenialOfServicePayout.sol, fonction payAll
- **Source :** Slither (calls-loop) et test Forge
- **Sévérité :** Élevée
- **Statut :** Confirmé par le test d'exploitation d'E5
- **Cause racine :** tous les paiements dépendent d'une seule boucle
- **Impact :** personne n'est payé si un destinataire refuse
- **Correction :** pull payments, chacun retire son argent

### DOS-02 – Alerte reentrancy-eth
- **Emplacement :** DenialOfServicePayout.sol, fonction payAll
- **Sévérité :** Faible
- **Statut :** Aucun double paiement identifié, car le montant est remis à zéro avant l'envoi. Scénario non testé par E5.

### DOS-03 – Autres alertes
- **low-level-calls :** information, le résultat de l'appel est vérifié.
- **cache-array-length :** optimisation du gas, pas un problème de sécurité.

## 7. Conclusion
- Slither n'a pas détecté Access Control, Signature Replay et Front-running.
- Une absence d'alerte ne prouve pas qu'un contrat est sûr.
- Les tests et la revue humaine restent nécessaires.

## 8. Limites
- Les résultats Slither d'E1 et le module d'E3 sont en attente.
- L'audit porte uniquement sur les contrats du laboratoire.