# Notes : Reentrancy (E1)

## Notions
- `payable` : la fonction peut recevoir de l'Ether.
- `msg.sender` : appelant direct (compte ou contrat). `msg.value` : montant envoye, en wei.
- `call{value: x}("")` : envoie l'Ether et execute le code du destinataire.
- Etat (storage) : donnees conservees entre les transactions.

## Le risque
Pendant un `call`, le destinataire reprend la main. S'il rappelle `withdraw`
avant la mise a jour du credit, le contrat croit que ce credit existe encore.

## Checks-Effects-Interactions (a expliquer a l'equipe)
1. Check : verifier les conditions.
2. Effect : mettre a jour l'etat.
3. Interaction : appeler l'exterieur en dernier.
