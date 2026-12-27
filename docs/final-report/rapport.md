# Rapport final – EtherShield

- **Équipe :** Aymen (E1), Bassem (E2), Nidhal (E3), Aziz (E4), Wael (E5)
- **Rédaction :** E4
- **Date :** 26/12/2026
- **Version de Slither :** 0.11.6
- **Commits audités :** voir la partie 2
- **État :** version à relire par les cinq étudiants

> **Édition consolidée.** La compilation et les 83 tests ont été vérifiés ensemble sous Forge 1.7.1. Les constats Slither, les références Git et les démonstrations Anvil proviennent des contributions initiales. Les nouvelles sorties figurent dans `blockchain/reports/integration/`.

## 1. Résumé
EtherShield est un laboratoire de sécurité Ethereum. Nous étudions six failles connues des smart contracts. Pour chacune, nous avons écrit un contrat vulnérable, un test qui prouve l'attaque, une version corrigée et des tests qui montrent que l'attaque est bloquée.

### Les six failles
1. **Reentrancy :** sévérité critique, détectée par Slither
2. **Access Control :** sévérité élevée, non détectée par Slither
3. **tx.origin :** sévérité élevée, détectée par Slither
4. **Signature Replay :** sévérité élevée, non détectée par Slither
5. **Front-running / MEV :** sévérité moyenne, non détectée par Slither
6. **Denial of Service :** sévérité élevée, détectée par Slither

**Pour les six :** l'attaque est prouvée par un test, puis bloquée après correction.

**Résultat principal :** Slither détecte 3 failles sur 6. Les trois autres ont été trouvées par la revue humaine et prouvées par les tests.

## 2. Périmètre et environnement

### Périmètre autorisé
- **Inclus :** les contrats du laboratoire, sur Anvil en local, avec des comptes et des fonds fictifs.
- **Exclus :** les réseaux publics, les contrats tiers, les vraies clés privées et les fonds réels.

### Architecture
```text
Contrats Solidity (src/vulnerable et src/fixed)
        |
        +--> Forge   : tests d'exploitation, régression, fuzzing, invariants
        +--> Anvil   : blockchain locale (chain ID 31337) pour la démonstration
        +--> Slither : analyse statique
        |
        v
Rapports (reports/) --> fiches et audit (docs/)
```

### Outils
- **Solidity 0.8.28**
- **Foundry (Forge et Anvil)**
- **Slither 0.11.6**
- **OpenZeppelin 5.4.0 et forge-std 1.18.0** 

### Versions auditées
- **Reentrancy (E1) :** branche feature/e1-aymen, commit 0a1cdf0
- **Access Control (E2) :** branche student-2-bassem, commit adc1362
- **tx.origin (E3) :** branche feature/e3-nidhal, commit 56b6a43
- **Signature Replay (E4) :** branche feature/e4-aziz, commits e3b1cd3 (vulnérable) et 38eb9e4 (corrigé)
- **Front-running et DoS (E5) :** branche feature/e5-wael, commits ae5855e (vulnérable) et 120ad18 (corrigé)

## 3. Méthodologie
Pour chaque faille :
1. Écrire le contrat vulnérable et le test qui prouve l'attaque.
2. Analyser le code avec Slither et à la main.
3. Écrire la correction sans supprimer la version vulnérable.
4. Relancer la même attaque : elle doit échouer. L'usage normal doit toujours fonctionner.
5. Ajouter du fuzzing et des invariants, puis relancer Slither.

### Niveaux de sévérité
- **Critique :** perte totale des fonds ou du contrôle du contrat.
- **Élevée :** perte importante ou action sensible non autorisée.
- **Moyenne :** impact limité ou conditions particulières nécessaires.
- **Faible :** impact mineur.
- **Information :** amélioration conseillée, sans risque direct.

## 4. Vulnérabilités étudiées

### 4.1 Reentrancy (E1)
- **Description :** un contrat attaquant rappelle le retrait avant la fin du premier.
- **Préconditions :** l'attaquant est un contrat qui a fait un dépôt, et d'autres personnes ont aussi déposé des fonds.
- **Cause racine :** `ReentrancyVault.withdraw` envoie l'argent (ligne 20) avant de mettre le crédit à zéro (ligne 23).
- **Impact :** l'attaquant dépose 1 ETH et récupère 11 ETH. La victime ne peut plus retirer ses 10 ETH.
- **Preuve :** `test_Exploit_DrainsVault`
- **Sévérité :** Critique, car l'attaquant agit seul et vide le contrat.
- **Correction :** `SecureVault` met le crédit à zéro avant l'envoi (Checks-Effects-Interactions). Le verrou `nonReentrant` ajoute une deuxième protection.
- **Validation :** `test_ReentrancyIsBlocked`. L'attaquant récupère seulement son 1 ETH.
- **Limite :** le verrou protège ce contrat, pas les interactions entre plusieurs contrats.

### 4.2 Access Control (E2)
- **Description :** une fonction sensible peut être appelée par tout le monde.
- **Préconditions :** aucune. N'importe quel compte peut attaquer.
- **Cause racine :** `AccessControlRegistry.setCriticalParameter` (ligne 32) ne vérifie jamais le rôle de l'appelant.
- **Impact :** un compte sans rôle change le paramètre de 100 à 9999.
- **Preuve :** `testExploit_UnauthorizedAccountChangesSetting`
- **Sévérité :** Élevée, car aucun privilège n'est nécessaire. Elle n'est pas critique, car le contrat ne contient pas de fonds.
- **Correction :** `SecureRoleRegistry` utilise `onlyRole(EDITOR_ROLE)` d'OpenZeppelin.
- **Validation :** `testRegression_UnauthorizedAccountRejected` et `testRegression_RevokedRoleCannotEdit`
- **Limite :** si le compte admin est compromis, il peut donner le rôle à n'importe qui.

### 4.3 tx.origin (E3)
- **Description :** le wallet croit que le owner a demandé un transfert, alors que c'est un contrat piégé qui l'appelle.
- **Préconditions :** le wallet contient des fonds et le owner appelle le contrat de l'attaquant.
- **Cause racine :** `TxOriginWallet.transferFunds` vérifie `tx.origin` (ligne 25), donc le compte qui a lancé la transaction, et pas l'appelant direct.
- **Impact :** le wallet passe de 10 ETH à 0.
- **Preuve :** `testExploit_TxOrigin_IntermediateContractBypassesIntendedCallerCheck`
- **Sévérité :** Élevée. Tous les fonds sont perdus, mais il faut d'abord tromper le owner.
- **Correction :** `SecureOwnerRegistry` vérifie `msg.sender` avec `onlyOwner`.
- **Validation :** `testRegression_OnlyDirectAuthorizedCallerCanExecute`. Le wallet garde ses 10 ETH.
- **Limite :** si la clé du owner est volée, les fonds sont perdus.

### 4.4 Signature Replay (E4)
- **Description :** une signature valide est utilisée plusieurs fois.
- **Préconditions :** l'attaquant possède une signature d'Alice. Il n'a pas besoin de sa clé privée.
- **Cause racine :** `ReplayRegistry.claimPoints` ajoute les points (ligne 33) sans marquer la signature comme utilisée.
- **Impact :** Bob obtient 200 points alors qu'Alice en a autorisé 100. Il peut recommencer autant de fois qu'il veut.
- **Preuve :** `test_Exploit_SameSignatureUsedTwice`
- **Sévérité :** Élevée, car l'attaque est simple et répétable. Les points n'ont pas de valeur réelle.
- **Correction :** `SecureSignedRegistry` ajoute trois protections :
  - **Nonce :** chaque signature ne fonctionne qu'une fois. C'est la protection principale.
  - **Deadline :** une signature expirée est refusée.
  - **Domaine EIP-712 :** la signature est liée à un seul contrat et à une seule blockchain.
- **Validation :** `test_Replay_IsRejected`. Bob garde 100 points.
- **Limite :** si la clé privée d'Alice est volée, le voleur peut signer de nouveaux messages.

### 4.5 Front-running / MEV (E5)
- **Description :** l'attaquant copie une transaction en attente et fait passer la sienne avant.
- **Préconditions :** l'attaquant voit la transaction et réussit à être placé en premier.
- **Cause racine :** dans `FrontRunningSale.claim` (ligne 16), la réponse est visible avant l'exécution et le premier arrivé gagne.
- **Impact :** Mallory copie la réponse d'Alice et gagne le ticket à sa place.
- **Preuve :** `test_exploit_copiedTransactionWins`
- **Sévérité :** Moyenne. Le résultat est injuste, mais le contrat ne contient pas de fonds.
- **Correction :** `SecureCommitReveal` demande d'abord une empreinte secrète, puis la réponse. L'empreinte est liée au joueur, donc la copier ne sert à rien.
- **Validation :** `test_copiedCommitmentIsUseless` et `test_copiedRevealFails_aliceWins`
- **Limite :** l'ordre des transactions est simulé dans le test. Entre deux joueurs qui se sont engagés à temps, l'ordre compte encore.

### 4.6 Denial of Service (E5)
- **Description :** un seul destinataire bloque les paiements de tout le monde.
- **Préconditions :** un destinataire enregistré refuse de recevoir l'ETH.
- **Cause racine :** `DenialOfServicePayout.payAll` (ligne 29) paie tout le monde dans une seule boucle. Un échec annule tout.
- **Impact :** Alice et Bob reçoivent 0, et 3 ETH restent bloqués dans le contrat.
- **Preuve :** `test_exploit_oneRecipientBlocksEveryone`
- **Sévérité :** Élevée, car les fonds restent bloqués.
- **Correction :** `SecurePullPayments` laisse chacun retirer son argent (pull payments).
- **Validation :** `test_refuserDoesNotBlockAlice`
- **Limite :** l'argent du destinataire qui refuse reste dans le contrat.

## 5. Résultats Slither

**En tout : 10 alertes sur les contrats vulnérables, 7 sur les contrats corrigés.**

### Alertes par module
- **Reentrancy :** 2 avant correction, 1 après (low-level-calls)
- **Access Control :** 0 avant, 0 après
- **tx.origin :** 4 avant, 2 après (missing-zero-check et low-level-calls)
- **Signature Replay :** 0 avant, 1 après (timestamp)
- **Front-running et DoS :** 4 avant, 3 après (2 timestamp et 1 low-level-calls)

### Analyse
- **Failles détectées :** reentrancy-eth, tx-origin, arbitrary-send-eth et calls-loop.
- **Faux négatifs :** Access Control, Signature Replay et Front-running. Slither cherche des motifs de code connus ; il ne connaît pas nos règles métier.
- **Faux positifs :** timestamp dans Signature Replay, car une deadline doit utiliser l'heure du bloc, et reentrancy-eth dans le contrat DoS, car le montant est remis à zéro avant l'envoi.
- **Risques acceptés :** missing-zero-check dans tx.origin et timestamp dans commit-reveal.
- **Non applicable :** low-level-calls, car le résultat de l'appel est toujours vérifié.

Le détail de chaque alerte est dans [l'audit consolidé](../audit-findings.md).

## 6. Résultats des tests

Commande utilisée dans chaque module : `forge test -vv`

**En tout : 83 tests réussis, 0 échec.**

### Tests par module
- **Reentrancy : 10 tests.** 1 d'exploitation, 3 de régression, 2 de fuzzing, 2 invariants, 2 d'apprentissage
- **Access Control : 23 tests.** 4 d'exploitation, 7 de régression, 4 de fuzzing, 3 invariants, 5 d'apprentissage
- **tx.origin : 17 tests.** 3 d'exploitation, 6 de régression, 3 de fuzzing, 3 invariants, 2 d'apprentissage
- **Signature Replay : 20 tests.** 3 d'exploitation, 9 de régression, 5 de fuzzing, 3 invariants
- **Front-running et DoS : 13 tests.** 3 d'exploitation, 8 de régression, 1 de fuzzing, 1 invariant

### Remarques
- Les tests d'exploitation comprennent aussi des tests d'usage normal sur le contrat vulnérable.
- Chaque test de fuzzing utilise 256 essais.
- Les sorties enregistrées par chaque étudiant sont sous `blockchain/reports/E1/` à `blockchain/reports/E5/`.
- Ces nombres viennent de Forge 1.5.1. Forge 1.11.0 compte les invariants d'un même contrat comme un seul test, donc le total affiché est plus petit : par exemple 18 pour Signature Replay. Les tests sont les mêmes.

## 7. Reproduire la démonstration

### Préparation

Depuis la racine EtherShield, exécuter `bash scripts/verify.sh`. Les bibliothèques sont incluses. Les commandes suivantes sont celles des étudiants pour leur réseau Anvil local, avec des comptes fictifs. Pour les scripts Solidity, se placer dans `blockchain/` et démarrer Anvil sur le port 8545 dans un autre terminal. Pour les scripts Bash, revenir à la racine EtherShield.

### Démonstration de Signature Replay
1. Terminal 1 : lancer `anvil`.
2. Terminal 2, depuis `blockchain/` :
```bash
forge script script/DemoReplay.s.sol --rpc-url http://127.0.0.1:8545 --unlocked --sender 0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266 --broadcast
```
3. Résultat attendu : 200 points sur le contrat vulnérable, 100 points sur le contrat corrigé, et « Nonce invalide ».

### Démonstrations des autres modules

**Reentrancy** : lancer `anvil` dans un autre terminal, puis depuis `blockchain/` :
```bash
forge script script/DemoReentrancy.s.sol --rpc-url http://127.0.0.1:8545 --broadcast --unlocked
```
Résultat attendu : l'attaquant a 11 ETH avec le contrat vulnérable, et 1 ETH avec le contrat corrigé.

**Access Control** : depuis la racine EtherShield :
```bash
bash scripts/demo-access-control.sh
```
Résultat attendu : la valeur passe à 9999 sur le contrat vulnérable. L'attaque est refusée sur le corrigé.

**tx.origin** : depuis la racine EtherShield :
```bash
bash scripts/demo-tx-origin.sh
```
Résultat attendu : le wallet vulnérable est vidé. Le wallet corrigé refuse l'attaque et garde ses 10 ETH.

**Denial of Service** : arrêter Anvil, puis depuis la racine EtherShield :
```bash
bash scripts/demo-anvil.sh
```
Résultat attendu : tout est bloqué sur le contrat vulnérable. Alice et Bob sont payés avec le contrat corrigé.

Le Front-running est montré avec les tests Forge. Il n'a pas de démonstration sur Anvil.

### Analyse Slither
Depuis le dossier `blockchain/` :
```bash
python -m pip install slither-analyzer==0.11.6
python -m slither . --filter-paths "lib|test"
```
L’analyse initiale de Signature Replay relevait une alerte temporelle sur le contrat corrigé. La commande ci-dessus couvre désormais le projet fusionné.

## 8. Limites et conclusion

### Limites
- Tous les tests sont locaux. Ils ne prouvent rien sur un vrai réseau.
- Le fuzzing essaie beaucoup de valeurs, mais ce n'est pas une preuve mathématique.
- Seules les six failles du cahier des charges sont étudiées.
- Les contrats corrigés sont pédagogiques. Ils ne sont pas prêts pour la production.
- La fusion locale a été testée. La validation sur GitHub et la soutenance restent à effectuer.

### Améliorations possibles
- Utiliser un compte multisig pour les rôles admin et owner.
- Tester le front-running avec de vraies transactions en attente.
- Tester le contrat DoS avec un destinataire qui rappelle le contrat.

### Conclusion
Les six attaques fonctionnent sur les contrats vulnérables et échouent sur les contrats corrigés. Un outil automatique ne suffit pas : Slither a manqué la moitié des failles. La sécurité vient de la combinaison de l'analyse automatique, de la revue humaine et des tests.
