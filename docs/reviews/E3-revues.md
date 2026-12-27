# Revues croisées réalisées par E3

> À remplir par E3 **après** lecture du code et exécution des tests du coéquipier. Le relecteur doit être une autre personne que l'auteur.
>
> Le plan se contredit : la section 1 attribue à E3 la revue d'E4 (Signature Replay) ; les sections 4.4 et 10 lui attribuent celle d'E2 (Access Control). À trancher en équipe.

## Commun
- [x] Tests relancés par moi.Date : `27/12/2026`
- [x] Les assertions mesurent un état avant / après.
- [x] Contrat vulnérable commenté comme tel ; aucun réseau public ni secret.

## Access Control (E2)
- [x] L'attaquant n'a réellement aucun rôle avant l'attaque.
- [x] La valeur protégée change dans la version vulnérable, pas dans la version corrigée.
- [x] (Phase 5) Un rôle révoqué est refusé ; un editor actif est accepté.

## Signature Replay (E4)
- [x] La **même** signature est acceptée deux fois dans la version vulnérable.
- [x] (Phase 5) Second usage, signature expirée, mauvais nonce, mauvaise chaîne et mauvais contrat sont refusés.
- [x] La clé utilisée est une clé de test créée dans le test.

## Conclusion
 Décision : approuvé 
