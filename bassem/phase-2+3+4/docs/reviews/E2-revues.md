# Revues croisées réalisées par E2

> À remplir par E2 **après** lecture du code et exécution des tests du coéquipier. Rien n'est validé tant que les cases sont vides.
>
> Le plan se contredit : la section 1 attribue à E2 la revue d'E3 (tx.origin) ; les sections 4.4 et 10 lui attribuent celle d'E1 (Reentrancy). À trancher en équipe.

## Commun
- [ ] La PR compile et ses tests ont été relancés par moi. Commit : `________` Date : `________`
- [ ] Les assertions mesurent un état avant / après, pas seulement l'absence de revert.
- [ ] Contrat vulnérable commenté comme tel ; aucun réseau public ni secret.

## Reentrancy (E1)
- [ ] `ReentrancyVault` fait l'appel externe **avant** la mise à jour du crédit.
- [ ] L'attaquant retire plus que son dépôt et un autre déposant y perd.
- [ ] Le vault contient assez de fonds d'autres comptes pour que l'attaque soit réelle.
- [ ] (Phase 5) `SecureVault` met à jour le crédit avant l'appel ; le retrait normal fonctionne.

## tx.origin (E3)
- [ ] Le test utilise `vm.prank(owner, owner)` : `tx.origin` est bien fixé.
- [ ] Le test vérifie que l'appelant direct est l'intermédiaire, pas l'owner.
- [ ] (Phase 5) `SecureOwnerRegistry` utilise `msg.sender` ; l'owner légitime peut toujours agir.

## Conclusion
Remarques : ________________   Décision : ☐ approuvé  ☐ à corriger
