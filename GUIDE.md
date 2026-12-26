# EtherShield : module Access Control (E2, Bassem)

Chaque dossier contient tout le travail des phases précédentes. Le dernier est la version complète.

| Dossier | Contenu ajouté | Tests |
|---|---|---|
| `phase-2` | Notes, conventions Solidity, mini-test | 5 |
| `phase-2+3` | Contrat vulnérable, test d'exploitation, fiche de vulnérabilité | 9 |
| `phase-2+3+4` | Audit Slither et findings | 9 |
| `phase-2+3+4+5` | Contrat corrigé et tests de régression | 16 |
| `phase-2+3+4+5+6` | Fuzzing, invariants, déploiement et démo Anvil | 23 |
| `phase-2+3+4+5+6+7` | Support de soutenance | 23 |

Les 3 invariants sont comptés comme un seul test par Forge : son total affiché est donc 21 pour les deux derniers dossiers.

## Lancer les tests

Prérequis : Foundry. Depuis la racine du dépôt :

```bash
cd "bassem/phase-2+3+4+5+6+7"
bash scripts/setup.sh
bash scripts/test-access-control.sh all
```

Une seule suite : remplacer `all` par `learning`, `exploit`, `regression`, `fuzz` ou `invariant`.

## Contrôle des tests et démo locale

```bash
bash scripts/mutation-access-control.sh
bash scripts/demo-access-control.sh
```

La mutation retire la protection dans une copie temporaire : les échecs `[FAIL]` sont attendus. La démo utilise uniquement Anvil en local, sans clé privée.

## Audit Slither

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install slither-analyzer==0.11.6
bash scripts/audit-access-control.sh vulnerable
bash scripts/audit-access-control.sh fixed
```

Les résultats sont enregistrés dans `blockchain/reports/`.
