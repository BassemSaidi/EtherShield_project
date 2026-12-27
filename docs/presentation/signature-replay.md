# Soutenance – Signature Replay et audit (E4)

## 1. Le problème
Alice signe une autorisation de 100 points pour Bob. Le contrat vérifie qui a signé, mais pas si la signature a déjà servi. Bob peut donc la réutiliser.

## 2. Démonstration
1. Terminal 1 : lancer `anvil`.
2. Terminal 2, depuis `blockchain/` :
   `forge script script/DemoReplay.s.sol --rpc-url http://127.0.0.1:8545 --unlocked --sender 0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266 --broadcast`
3. Montrer le résultat :
   - Contrat vulnérable : 200 points au lieu de 100.
   - Contrat corrigé : 100 points, rejeu refusé avec « Nonce invalide ».
4. Lancer `forge test -vv` : 83 tests réussis pour tout le projet, dont 20 pour Signature Replay.

## 3. La correction
- **Nonce :** bloque la deuxième utilisation.
- **Deadline :** limite la durée de validité.
- **EIP-712 :** lie la signature à un contrat et à une blockchain.

## 4. Audit Slither de mon module
- **Contrat vulnérable :** 0 alerte. C'est un faux négatif, car Slither ne connaît pas notre règle.
- **Contrat corrigé :** 1 alerte timestamp. C'est un faux positif, car une deadline doit utiliser l'heure du bloc.
- **Conclusion :** un outil ne remplace pas la revue humaine et les tests.

## 5. Audit des six modules
- **Contrats vulnérables :** 10 alertes. **Contrats corrigés :** 7 alertes, toutes expliquées.
- **Slither a détecté 3 failles sur 6 :** Reentrancy, tx.origin et Denial of Service.
- **Il a manqué les 3 autres :** Access Control, Signature Replay et Front-running. Ce sont des erreurs de logique : Slither ne connaît pas nos règles.
- **Pourquoi reste-t-il des alertes après correction ?** Elles ne concernent pas les failles. Exemple : `call` est signalé, mais son résultat est vérifié.
- **Critique ou élevée ?** Reentrancy est critique, car l'attaquant agit seul et vide le contrat. tx.origin est élevée, car il faut d'abord tromper le owner.

## 6. Limites
- Tests locaux, avec des comptes fictifs.
- Si la clé privée d'Alice est volée, le nonce ne protège pas.
- Les signatures d'un même compte doivent être utilisées dans l'ordre.
