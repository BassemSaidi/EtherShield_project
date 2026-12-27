# Matrice de tests (responsable : E3)

> Si l'équipe possède déjà ce fichier (phase 1), ajouter les lignes au lieu de l'écraser.
> **Statut :** « testé » : les tests passent dans le projet fusionné (`forge test`, 83 réussis, 0 échec, voir `blockchain/reports/integration/forge.txt`). « validé » demande en plus la revue d'un coéquipier.

| Module | Acteurs | Précondition | Action | Résultat, version vulnérable | Résultat, version corrigée | Propriétaire | Statut |
|---|---|---|---|---|---|---|---|
| Reentrancy | user, attacker | vault financé par plusieurs comptes | rappel de `withdraw` pendant le retrait | retrait supérieur au crédit | retrait limité au crédit | E1 | testé, revue à finaliser |
| Access Control | admin, editor, attacker | attacker sans rôle | modifie le paramètre | accepté | refusé, valeur inchangée | E2 | testé, revue à finaliser |
| tx.origin | owner, attacker, intermédiaire | wallet financé | owner appelle l'intermédiaire | wallet vidé | refusé, solde inchangé | E3 | testé, revue à finaliser |
| tx.origin | owner | wallet financé | appel direct | accepté | accepté | E3 | testé, revue à finaliser |
| Signature Replay | signataire, relayer | une signature valide | soumet deux fois la signature | acceptée deux fois | second usage refusé | E4 | testé, revue à finaliser |
| Front-running / MEV | user, attacker | opération visible | l'attaquant passe avant | résultat modifié | valeur cachée jusqu'au reveal | E5 | testé, revue à finaliser |
| DoS | bénéficiaires, destinataire qui refuse | paiements dus | paiement global | tout est bloqué | les autres retirent | E5 | testé, revue à finaliser |

## Règle de validation
Une ligne passe à « validé » seulement avec : la commande exécutée, le commit, un test d'attaque **et** un test d'usage légitime, et le nom du relecteur.
