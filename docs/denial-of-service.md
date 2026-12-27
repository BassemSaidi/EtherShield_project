# Déni de service (DenialOfServicePayout)

- Description : tous les destinataires sont payés dans une seule boucle.
- Cause racine : un seul appel externe en échec annule toute la transaction.
- Préconditions : un destinataire enregistré refuse l'ETH.
- Impact : aucun destinataire ne peut être payé et les fonds restent bloqués (aucune fonction de retrait de la liste).
- Sévérité : élevée (blocage permanent des fonds).
- Preuve : `test_exploit_oneRecipientBlocksEveryone` - Alice et Bob reçoivent 0, le contrat garde 3 ethers.
- Limite : une très longue liste pourrait aussi dépasser la limite de gas ; ce n'est pas testé ici.
