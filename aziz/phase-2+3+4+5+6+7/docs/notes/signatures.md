# Phase 2 : fondamentaux des signatures (E4)

## 1. Notions
- **ECDSA :** algorithme de signature d'Ethereum. Il permet de retrouver l'adresse du signataire.
- **Digest :** empreinte du message. C'est elle qui est signée.
- **Nonce :** numéro à usage unique qui empêche le rejeu.
- **Deadline :** date limite de validité de la signature.
- **EIP-712 :** format standard qui lie la signature à un contrat et à une blockchain.

## 2. Scénario retenu
- **Alice :** signataire autorisée à attribuer des points.
- **Bob :** bénéficiaire malveillant.
- **Règle :** une signature d'Alice donne des points une seule fois.
- **Attaque :** Bob soumet deux fois la même signature de 100 points.
- **Impact attendu :** Bob obtient 200 points au lieu de 100.

## 3. Pourquoi l'attaque fonctionne
La signature est authentique les deux fois. Le contrat vérifie qui a signé, mais pas si la signature a déjà été utilisée.

## 4. Données à signer dans la version corrigée
- Bénéficiaire
- Nombre de points
- Nonce
- Deadline
- Domaine EIP-712 : nom, version, chain ID et adresse du contrat

## 5. Cas de test prévus

### Contrat vulnérable
1. Première utilisation : acceptée, Bob a 100 points.
2. Même signature réutilisée : acceptée, Bob a 200 points.

### Contrat corrigé
1. Première utilisation : acceptée, Bob a 100 points.
2. Même signature réutilisée : refusée, Bob garde 100 points.
3. Signature expirée : refusée.
4. Mauvais nonce : refusé.
5. Signature d'une autre personne : refusée.
6. Montant modifié après signature : refusé.
7. Signature prévue pour un autre contrat ou une autre blockchain : refusée.