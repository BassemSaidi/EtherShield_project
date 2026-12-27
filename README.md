# EtherShield | Projet universitaire

Les cinq contributions forment un seul projet Foundry. Utiliser uniquement un laboratoire local avec des comptes fictifs. Les contrats pédagogiques ne sont pas destinés à la production.

## Démarrage sous Windows avec Ubuntu / WSL2

Extraire le ZIP, ouvrir le dossier EtherShield dans le terminal Ubuntu, puis vérifier que Forge est disponible.

```bash
forge --version
bash scripts/verify.sh
```

Si Forge est introuvable, installer Foundry dans Ubuntu en suivant https://getfoundry.sh/introduction/installation/ puis rouvrir le terminal. La première compilation peut télécharger Solidity 0.8.28. Les sources de forge-std 1.18.0 et OpenZeppelin Contracts 5.4.0 sont incluses dans blockchain/lib avec leurs licences. Aucune initialisation Git ou installation de bibliothèques supplémentaire n’est nécessaire.

## Résultats de la fusion

Forge 1.7.1 et Solidity 0.8.28 ont compilé le projet et exécuté 25 suites, soit 83 tests réussis, aucun échec et aucun test ignoré. Les six avertissements de compilation concernent les comparaisons temporelles avec block.timestamp. Voir [la compilation](blockchain/reports/integration/compilation.txt) et [les tests](blockchain/reports/integration/forge.txt).

| Contribution | Thème | Tests |
|---|---|---:|
| E1 · Aymen | Réentrance | 10 |
| E2 · Bassem | Contrôle d’accès | 23 |
| E3 · Nidhal | Autorisation par tx.origin | 17 |
| E4 · Aziz | Rejeu de signature | 20 |
| E5 · Wael | Front-running et déni de service | 13 |

## Repères

- [Rapport d’audit](docs/final-report/rapport.md) et [modèle de menace](docs/threat-model.md).
- blockchain/src contient les six paires de contrats. Les tests sont dans blockchain/test.
- blockchain/reports/E1 à E5 contiennent les sorties historiques des étudiants. Slither et les démonstrations Anvil restent à valider sur la fusion. Le workflow GitHub Actions est fourni, sans exécution distante.
- Les fichiers de phase 7 ont été regroupés sans modifier les sources Solidity. Les documents de cadrage d’Aziz viennent de la phase 1. La configuration commune reprend celle de Bassem et Nidhal. Les scripts actifs sont dans scripts et blockchain/script. Les anciennes consignes et variantes de scripts dans docs/historique restent des archives avec leurs chemins d’origine.
- La branche de travail et l’historique Git ne sont pas inclus dans les ZIP sources. Le périmètre couvre les six thèmes obligatoires du plan, sans les extensions facultatives React, FastAPI ou SQLite.
