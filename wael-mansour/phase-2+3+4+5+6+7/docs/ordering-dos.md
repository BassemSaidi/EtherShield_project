# Phase 2 - Ordre des transactions et déni de service

## Ordre des transactions (front-running / MEV)
Les transactions en attente sont visibles avant leur inclusion dans un bloc, et celui qui
construit le bloc choisit leur ordre. Si le résultat d'une fonction dépend de qui arrive en
premier, une personne qui copie une transaction en attente peut passer devant son auteur.

Scénario de laboratoire (non financier) : le premier compte qui soumet le bon code devient
le gagnant. Alice envoie le code ; Mallory le voit, le copie et est exécuté en premier.

Défense : commit-reveal. Les joueurs publient d'abord une empreinte liée à leur compte, au
contrat et à la chaîne. Ils ne révèlent le code qu'après la clôture des engagements.

## Déni de service par appel externe
Une boucle qui paie plusieurs comptes dans une seule transaction échoue entièrement si l'un
des appels échoue et que cet échec annule la transaction.

Scénario de laboratoire : un contrat destinataire refuse l'ETH, donc personne n'est payé.

Défense : paiements par retrait (pull payments). Chaque destinataire a un crédit séparé et le retire.

## Acteurs
| Scénario | Légitime | Attaquant | Propriété violée |
|---|---|---|---|
| Ordre | Alice | Mallory | Celui qui a résolu doit être le gagnant |
| DoS | Alice, Bob | Contrat qui refuse | Un destinataire ne doit pas bloquer les autres |
