# Front-running (FrontRunningSale)

- Description : le premier compte qui soumet le bon code gagne.
- Cause racine : la réponse est publique tant que la transaction est en attente et le résultat dépend de l'ordre.
- Préconditions : l'attaquant voit la transaction en attente et est placé en premier.
- Impact : la personne qui a légitimement résolu perd le ticket.
- Sévérité : moyenne (résultat injuste, le contrat ne détient aucun fonds).
- Preuve : `test_exploit_copiedTransactionWins` - le gagnant est Mallory, Alice est rejetée.
- Limite : le test simule l'ordre en appelant dans cet ordre ; il ne fait pas tourner un vrai mempool.
