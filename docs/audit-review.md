# Phase 4 - Audit des contrats E5 (Slither 0.11.6)

Périmètre : uniquement les quatre contrats de Wael Mansour. Les autres modules n'ont pas été relus.
Commit audité : ae5855e (versions vulnérables) ; contrats corrigés tels que commités en phase 5.

Commande : `slither . --filter-paths "test|src/fixed"` (ou `"test|src/vulnerable"`), sorties brutes dans blockchain/reports/E5/.

| Contrat | Alerte | Sévérité | Statut et justification |
|---|---|---|---|
| DenialOfServicePayout | calls-loop | Élevée | Confirmé. Un seul appel en échec bloque tout le lot (test d'exploitation). |
| DenialOfServicePayout | reentrancy-eth | Faible | Slither la classe plus haut. `owed` est remis à zéro avant l'appel : aucun double paiement trouvé. Un `addRecipient` réentrant est réservé au propriétaire. Non testé. |
| DenialOfServicePayout | low-level-calls | Information | Voulu. La valeur de retour est vérifiée. |
| DenialOfServicePayout | cache-array-length | Information | Optimisation de gas, pas un problème de sécurité. |
| SecureCommitReveal | timestamp (commit, reveal) | Faible | Accepté. Un producteur de blocs peut décaler légèrement le temps ; les fenêtres du laboratoire durent 1 heure. |
| SecurePullPayments | low-level-calls | Information | Voulu. L'état est mis à jour d'abord, la valeur de retour est vérifiée. |

## Non détecté
Slither n'a rien signalé sur l'ordre des transactions dans FrontRunningSale. C'est un défaut de
conception, montré par le test d'exploitation.
