# Soutenance : partie E2, Access Control

## Avant de passer
Depuis la racine EtherShield (les bibliothèques sont déjà incluses) :
```bash
bash scripts/test-access-control.sh all
bash scripts/demo-access-control.sh
```

## Déroulé
| Étape | Montrer | Dire |
|---|---|---|
| 1. Contexte | `AccessControlRegistry.sol` | « Ce registre protège un paramètre. L'admin nomme des editors, et seuls les editors doivent le modifier. » |
| 2. Faille | `setCriticalParameter` | « Le rôle est enregistré, mais cette fonction ne le vérifie jamais. » |
| 3. Preuve | `test-access-control.sh exploit` | « L'attaquant n'a aucun rôle, et la valeur passe de 100 à 9999. Ce test qui passe démontre la faille. » |
| 4. Slither | rapport `slither-access-control-vulnerable.txt` | « Slither affiche zéro alerte, car il ne connaît pas notre règle métier. Le tableau vars-and-auth montre l'absence de condition. » |
| 5. Correction | `SecureRoleRegistry.sol` | « `onlyRole(EDITOR_ROLE)` vérifie l'appelant à chaque appel. L'admin n'est pas editor : c'est le moindre privilège. » |
| 6. Démo Anvil | `demo-access-control.sh` | « La même attaque réussit sur la version vulnérable et est refusée sur la version corrigée. » |
| 7. Tests avancés | sorties fuzz, invariant, mutation | « Si on retire la protection, ces tests échouent : ils détectent vraiment la faille. » |
| 8. Limites | fiche du module | « Un admin compromis reste un risque ; en production, on utiliserait un multisig. » |

**Plan B** si la démo échoue : montrer les sorties enregistrées dans `blockchain/reports/`, en précisant que ce sont des enregistrements.

## Questions probables
**Pourquoi `external` ne protège-t-il pas ?** Il interdit l'appel interne direct, mais tout compte peut appeler la fonction de l'extérieur.

**Pourquoi des rôles plutôt qu'un owner ?** Pour séparer les privilèges : gérer les accès et modifier la donnée sont deux droits distincts.

**Pourquoi `msg.sender` et pas `tx.origin` ?** `tx.origin` reste l'utilisateur d'origine même si un contrat malveillant relaie l'appel. C'est la faille d'E3.

**Slither n'a rien trouvé : est-il inutile ?** Non. Il détecte des motifs connus, pas une règle métier manquante. Il complète les tests et la revue.

**Fuzz ou invariant ?** Le fuzz varie les entrées d'un test. L'invariant vérifie une propriété après des séquences aléatoires d'appels.

**Quelle est la différence avec la réentrance ?** Ici l'appelant n'a pas le droit d'appeler. En réentrance, il a le droit, mais il rappelle la fonction avant la mise à jour de l'état.
