# Audit consolidé – EtherShield

- **Outil :** Slither 0.11.6 (102 détecteurs), Solidity 0.8.28, et revue humaine
- **Consolidation :** E4
- **Relecteurs :** E2 et E5 (revue à faire)
- **Méthode :** les contrats vulnérables et les contrats corrigés sont analysés séparément
- **Contrôle :** les cinq analyses ont été relancées le 26/12/2026 sous Linux. Le nombre d'alertes est le même que dans les rapports enregistrés.

## Versions auditées

- **Reentrancy (E1) :** branche feature/e1-aymen, commit 0a1cdf0
- **Access Control (E2) :** branche student-2-bassem, commit adc1362
- **tx.origin (E3) :** branche feature/e3-nidhal, commit 56b6a43
- **Signature Replay (E4) :** branche feature/e4-aziz, commits e3b1cd3 (vulnérable) et 38eb9e4 (corrigé)
- **Front-running et DoS (E5) :** branche feature/e5-wael, commits ae5855e (vulnérable) et 120ad18 (corrigé)



## Résumé des alertes

**En tout : 10 alertes sur les contrats vulnérables, 7 sur les contrats corrigés.**

### Failles détectées par Slither (3 sur 6)
- **Reentrancy :** reentrancy-eth
- **tx.origin :** tx-origin et arbitrary-send-eth
- **Denial of Service :** calls-loop

### Failles non détectées par Slither (3 sur 6)
- **Access Control :** faux négatif
- **Signature Replay :** faux négatif
- **Front-running :** faux négatif

### Nombre d'alertes par module
- **Reentrancy :** 2 avant correction, 1 après
- **Access Control :** 0 avant, 0 après
- **tx.origin :** 4 avant, 2 après
- **Signature Replay :** 0 avant, 1 après
- **Front-running et DoS :** 4 avant, 3 après

## 1. Reentrancy (E1)
### RE-01 – Retrait réentrant
- **Emplacement :** ReentrancyVault.sol, fonction withdraw (appel externe ligne 20, mise à zéro ligne 23)
- **Source :** Slither (reentrancy-eth) et test Forge
- **Sévérité :** Critique, car tous les fonds des autres déposants peuvent être retirés
- **Statut :** Confirmé par test_Exploit_DrainsVault
- **Cause racine :** l'argent est envoyé avant la mise à zéro du crédit
- **Impact :** l'attaquant dépose 1 ETH et récupère 11 ETH
- **Correction :** Checks-Effects-Interactions et verrou nonReentrant
- **Validation :** test_ReentrancyIsBlocked ; l'alerte reentrancy-eth a disparu sur SecureVault.sol

### RE-02 – Alerte low-level-calls
- **Emplacement :** ReentrancyVault.sol et SecureVault.sol, fonction withdraw
- **Sévérité :** Information
- **Statut :** Non applicable. L'usage de `call` est volontaire et son résultat est vérifié.

## 2. Access Control (E2)
### AC-01 – Fonction sensible sans contrôle
- **Emplacement :** AccessControlRegistry.sol, fonction setCriticalParameter (ligne 32)
- **Source :** revue humaine ; Slither donne 0 alerte (faux négatif)
- **Sévérité :** Élevée, car aucun privilège n'est nécessaire
- **Statut :** Confirmé par testExploit_UnauthorizedAccountChangesSetting
- **Cause racine :** le rôle de l'appelant n'est jamais vérifié
- **Impact :** n'importe quel compte change le paramètre de 100 à 9999
- **Correction :** rôle explicite sur la fonction (onlyRole)
- **Validation :** testRegression_UnauthorizedAccountRejected et testRegression_RevokedRoleCannotEdit

## 3. tx.origin (E3)
### TX-01 – Autorisation basée sur tx.origin
- **Emplacement :** TxOriginWallet.sol, fonction transferFunds (ligne 25)
- **Source :** Slither (tx-origin et arbitrary-send-eth) et test Forge
- **Sévérité :** Élevée. Tous les fonds sont perdus, mais il faut d'abord tromper le owner. C'est pourquoi elle n'est pas « Critique ».
- **Statut :** Confirmé par testExploit_TxOrigin_IntermediateContractBypassesIntendedCallerCheck
- **Cause racine :** le contrat vérifie qui a lancé la transaction, pas qui l'appelle directement
- **Impact :** un contrat piégé, appelé par le owner, vide le wallet (de 10 ETH à 0)
- **Correction :** vérifier msg.sender avec onlyOwner (SecureOwnerRegistry.sol)
- **Validation :** testRegression_OnlyDirectAuthorizedCallerCanExecute ; les deux alertes ont disparu sur la version corrigée

Les alertes tx-origin et arbitrary-send-eth (ligne 27) ont la même cause racine. Elles forment donc un seul constat.

### TX-02 – Alerte missing-zero-check
- **Emplacement :** TxOriginWallet.sol (ligne 24) et SecureOwnerRegistry.sol (ligne 22), paramètre `to`
- **Sévérité :** Faible
- **Statut :** Confirmé, risque accepté. Un envoi vers l'adresse zéro perdrait les fonds, mais seule une erreur du owner peut le provoquer dans la version corrigée.

### TX-03 – Alerte low-level-calls
- **Emplacement :** TxOriginWallet.sol (ligne 27) et SecureOwnerRegistry.sol (ligne 24)
- **Sévérité :** Information
- **Statut :** Non applicable. L'usage de `call` est volontaire et son résultat est vérifié.

## 4. Signature Replay (E4)
### SR-01 – Signature réutilisable
- **Emplacement :** ReplayRegistry.sol, fonction claimPoints (ligne 33)
- **Source :** revue humaine ; Slither donne 0 alerte (faux négatif)
- **Sévérité :** Élevée, car l'attaque est simple, répétable et dépasse la limite signée par Alice
- **Statut :** Confirmé par test_Exploit_SameSignatureUsedTwice
- **Cause racine :** la signature n'est jamais marquée comme utilisée
- **Impact :** Bob obtient 200 points au lieu de 100
- **Correction :** nonce, deadline et domaine EIP-712
- **Validation :** test_Replay_IsRejected

### SR-02 – Alerte timestamp
- **Emplacement :** SecureSignedRegistry.sol, fonction claimPoints
- **Sévérité :** Information
- **Statut :** Faux positif, car une deadline doit utiliser l'heure du bloc. Le nonce bloque le rejeu dans tous les cas.

## 5. Front-running / MEV (E5)
### FR-01 – Résultat dépendant de l'ordre des transactions
- **Emplacement :** FrontRunningSale.sol, fonction claim (ligne 16)
- **Source :** revue humaine ; aucune alerte Slither sur l'ordre (faux négatif)
- **Sévérité :** Moyenne. Le résultat est injuste, mais le contrat ne contient pas de fonds.
- **Statut :** Confirmé par test_exploit_copiedTransactionWins
- **Cause racine :** la réponse est visible avant l'exécution et le premier arrivé gagne
- **Impact :** Mallory copie la réponse d'Alice, passe avant elle et gagne le ticket
- **Correction :** commit-reveal
- **Validation :** test_copiedCommitmentIsUseless et test_copiedRevealFails_aliceWins

### FR-02 – Alertes timestamp (2)
- **Emplacement :** SecureCommitReveal.sol, fonctions commit (ligne 26) et reveal (ligne 31)
- **Sévérité :** Faible
- **Statut :** Confirmé, risque accepté. Un léger décalage de l'heure a peu d'effet sur des phases d'une heure.

## 6. Denial of Service (E5)
### DOS-01 – Un paiement refusé bloque tous les autres
- **Emplacement :** DenialOfServicePayout.sol, fonction payAll (ligne 29)
- **Source :** Slither (calls-loop) et test Forge
- **Sévérité :** Élevée, car les fonds restent bloqués
- **Statut :** Confirmé par test_exploit_oneRecipientBlocksEveryone
- **Cause racine :** tous les paiements dépendent d'une seule boucle
- **Impact :** personne n'est payé si un destinataire refuse
- **Correction :** pull payments, chacun retire son argent
- **Validation :** test_refuserDoesNotBlockAlice ; l'alerte calls-loop a disparu sur SecurePullPayments.sol

### DOS-02 – Alerte reentrancy-eth
- **Emplacement :** DenialOfServicePayout.sol, fonction payAll
- **Sévérité :** Faible (Slither la classe plus haut)
- **Statut :** Faux positif pour le double paiement, car le montant est remis à zéro (ligne 28) avant l'envoi (ligne 29). Conclusion obtenue par lecture du code ; aucun test ne couvre ce scénario.

### DOS-03 – Autres alertes
- **low-level-calls** (DenialOfServicePayout.sol et SecurePullPayments.sol) : information, non applicable. Le résultat de l'appel est vérifié.
- **cache-array-length** (DenialOfServicePayout.sol) : optimisation du gas, pas un problème de sécurité.

## 7. Conclusion
- Les six failles sont confirmées par un test d'exploitation, et bloquées dans la version corrigée.
- Slither a détecté Reentrancy, tx.origin et Denial of Service.
- Slither n'a pas détecté Access Control, Signature Replay et Front-running : ce sont des erreurs de logique, pas des motifs de code connus.
- Les 7 alertes restantes sur les contrats corrigés sont expliquées ci-dessus. Aucune ne correspond à une des six failles.
- Une absence d'alerte ne prouve pas qu'un contrat est sûr. Les tests et la revue humaine restent nécessaires.
## 8. Limites
- L'audit porte uniquement sur les contrats du laboratoire.
- Si un contrat change avant la fusion, il faut relancer Slither.


