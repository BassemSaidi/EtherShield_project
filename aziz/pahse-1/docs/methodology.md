# Méthodologie – EtherShield

## 1. Outils
- **Solidity :** écriture des contrats.
- **Foundry (Forge et Anvil) :** tests et blockchain locale.
- **Slither :** analyse statique du code.
- **OpenZeppelin :** composants de sécurité.
- **Git et GitHub :** versions et revue du code.

## 2. Étapes pour chaque vulnérabilité
1. Écrire le contrat volontairement vulnérable.
2. Écrire un test qui prouve que l'attaque fonctionne.
3. Rédiger la fiche : cause, impact et preuve.
4. Analyser le code avec Slither et à la main.
5. Écrire la version corrigée sans supprimer la version vulnérable.
6. Vérifier que l'attaque est bloquée et que l'usage normal fonctionne.
7. Relancer Slither sur la version corrigée.
8. Faire relire le travail par un autre étudiant.

## 3. Niveaux de sévérité
- **Critique :** perte totale des fonds ou du contrôle du contrat.
- **Élevée :** perte importante ou action sensible non autorisée.
- **Moyenne :** impact limité ou conditions particulières nécessaires.
- **Faible :** impact mineur.
- **Information :** amélioration conseillée, sans risque direct.

## 4. Statut des alertes
- **Confirmé :** le problème est réel.
- **Faux positif :** l'alerte n'est pas un vrai problème, avec justification.
- **Non applicable :** l'alerte ne concerne pas notre contexte.
- **À investiguer :** une analyse supplémentaire est nécessaire.

## 5. Règles
- Tests uniquement en local, avec des comptes et des fonds fictifs.
- Seuls les résultats réellement observés sont rapportés.
- Chaque résultat indique la commande utilisée et le commit testé.