# Matrice de tests (responsable : E3)

> Si l'équipe possède déjà ce fichier (phase 1), ajouter les lignes au lieu de l'écraser.
> **Statut :** « à faire » tant que le propriétaire n'a pas exécuté ses tests dans le dépôt commun.

| Module | Acteurs | Précondition | Action | Résultat, version vulnérable | Résultat, version corrigée | Propriétaire | Statut |
|---|---|---|---|---|---|---|---|
| Reentrancy | user, attacker | vault financé par plusieurs comptes | rappel de `withdraw` pendant le retrait | retrait supérieur au crédit | retrait limité au crédit | E1 | à faire |
| Access Control | admin, editor, attacker | attacker sans rôle | modifie le paramètre | accepté | refusé, valeur inchangée | E2 | à faire |
| tx.origin | owner, attacker, intermédiaire | wallet financé | owner appelle l'intermédiaire | wallet vidé | refusé, solde inchangé | E3 | à faire |
| tx.origin | owner | wallet financé | appel direct | accepté | accepté | E3 | à faire |
| Signature Replay | signataire, relayer | une signature valide | soumet deux fois la signature | acceptée deux fois | second usage refusé | E4 | à faire |
| Front-running / MEV | user, attacker | opération visible | l'attaquant passe avant | résultat modifié | valeur cachée jusqu'au reveal | E5 | à faire |
| DoS | bénéficiaires, destinataire qui refuse | paiements dus | paiement global | tout est bloqué | les autres retirent | E5 | à faire |

## Règle de validation
Une ligne passe à « validé » seulement avec : la commande exécutée, le commit, un test d'attaque **et** un test d'usage légitime, et le nom du relecteur.
