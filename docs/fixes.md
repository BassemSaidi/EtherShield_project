# Phase 5 - Corrections

## Front-running -> SecureCommitReveal
Règle : un joueur ne peut révéler qu'une réponse sur laquelle il s'est engagé avant le début des révélations.
L'empreinte inclut le joueur, le contrat et l'identifiant de chaîne : la copier ne sert à rien.
Limites : entre deux joueurs honnêtes qui se sont tous deux engagés, l'ordre des révélations décide encore.
Un code court ou devinable pourrait être retrouvé à partir de `codeHash`. Un joueur qui connaît le code
et s'engage à temps peut aussi concourir.

## Déni de service -> SecurePullPayments
Règle : l'échec d'un destinataire ne doit pas affecter le paiement d'un autre.
Limites : un destinataire qui refuse toujours garde son propre crédit bloqué dans le contrat.
