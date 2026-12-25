# Threat model – EtherShield

## 1. Périmètre
Inclus : les six contrats vulnérables du projet, leurs versions corrigées et leurs tests, exécutés sur Anvil en local.

Exclus : réseaux publics, contrats tiers, vraies clés privées, fonds réels.

## 2. Actifs à protéger
- Les fonds fictifs déposés dans les contrats
- Les droits d'administration (owner et rôles)
- Les paramètres critiques des contrats
- Les signatures des utilisateurs
- La disponibilité des paiements et des retraits

## 3. Acteurs
- Owner : administre le contrat et possède des droits spéciaux.
- User : utilise le contrat normalement (dépôt, retrait, signature).
- Attacker : compte ou contrat malveillant, sans droits spéciaux, qui cherche à détourner le fonctionnement du contrat.

## 4. Menaces

### 4.1 Reentrancy
- **Attaque :** rappeler le retrait avant la mise à jour du solde.
- **Impact :** l'attaquant retire plus que son crédit.
- **Défense :** Checks-Effects-Interactions et ReentrancyGuard.

### 4.2 Access Control
- **Attaque :** appeler une fonction sensible qui ne vérifie pas les droits.
- **Impact :** un paramètre critique est modifié.
- **Défense :** rôles et moindre privilège.

### 4.3 tx.origin
- **Attaque :** pousser le owner à appeler un contrat malveillant, qui appelle ensuite le wallet.
- **Impact :** une action est déclenchée au nom du owner.
- **Défense :** vérifier msg.sender au lieu de tx.origin.

### 4.4 Signature Replay
- **Attaque :** soumettre à nouveau une signature valide déjà utilisée.
- **Impact :** la même action est exécutée plusieurs fois.
- **Défense :** nonce, deadline et domaine EIP-712.

### 4.5 Front-running / MEV
- **Attaque :** voir une transaction en attente et faire passer la sienne avant.
- **Impact :** l'attaquant obtient un avantage injuste.
- **Défense :** commit-reveal.

### 4.6 Denial of Service
- **Attaque :** refuser de recevoir un paiement.
- **Impact :** les paiements des autres sont bloqués.
- **Défense :** pull payments, chacun retire son argent.

## 5. Hypothèses et limites
- Les tests sont faits uniquement sur Anvil, avec des comptes et des fonds fictifs.
- L'ordre des transactions (front-running) est simulé dans les tests.
- Seules les six vulnérabilités du cahier des charges sont étudiées.
- Des tests réussis ne garantissent pas l'absence de toute autre faille.