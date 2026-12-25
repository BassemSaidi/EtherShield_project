# EtherShield: Student 2 (Access Control), all phases

`EtherShield_E2.zip` holds six folders. Each one contains everything from the phases before it.

| Folder | What it adds | Tests passing |
|---|---|---|
| `phase-2` | Notes, Solidity conventions, mini-test | 5 |
| `phase-2+3` | Vulnerable contract, exploit test, vulnerability sheet, review checklist | 9 |
| `phase-2+3+4` | Slither audit script, raw report, findings | 9 |
| `phase-2+3+4+5` | Fixed contract, regression tests, Slither on the fixed version | 16 |
| `phase-2+3+4+5+6` | Fuzz and invariant tests, Anvil deployment, live demo, mutation check | 23 |
| `phase-2+3+4+5+6+7` | Presentation script and likely questions | 23 |

To see everything, open the last folder. To submit step by step, use them in order.

## 1. Extract and install (in Ubuntu)

```bash
mkdir -p ~/projects && cd ~/projects
python3 -m zipfile -e /mnt/c/PATH/TO/EtherShield_E2.zip .
cd "EtherShield_E2/phase-2+3+4+5+6+7"
bash scripts/setup.sh
```

Slither is not installed on your Ubuntu yet:

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install slither-analyzer==0.11.6
```

## 2. Run

```bash
bash scripts/test-access-control.sh all
bash scripts/audit-access-control.sh vulnerable
bash scripts/audit-access-control.sh fixed
bash scripts/mutation-access-control.sh
bash scripts/demo-access-control.sh
```

The demo starts Anvil by itself if it is not already running.

## 3. Put it in the team repository

Do this once per phase, changing `P`. It leaves the team's `foundry.toml` and `.gitignore` alone.

```bash
P="$HOME/projects/EtherShield_E2/phase-2+3"
cd ~/projects/EtherShield
git switch main && git pull origin main
git switch -c feature/access-control
cp -r "$P/docs" "$P/scripts" .
mkdir -p blockchain && cp -r "$P/blockchain/src" "$P/blockchain/test" blockchain/
```

`phase-2` has no `src` folder, so leave `src` out for that one. From phase 6, also copy the `blockchain/script` folder.

If the repository has no `foundry.toml` yet, copy `blockchain/foundry.toml` and `.gitignore` too. If it has one, check that it uses Solidity 0.8.28 and has the two `remappings` lines from mine.

Commit the code **first**, then produce the reports, so that each report records the right commit:

```bash
bash scripts/setup.sh
git add docs scripts blockchain/src blockchain/test
git commit -m "feat: add vulnerable access control scenario"
bash scripts/test-access-control.sh all
git add blockchain/reports
git commit -m "docs: add access control test evidence"
git push -u origin feature/access-control
```

Use a separate branch and pull request for the fix (phase 5), for example `feature/access-control-fix`.

## 4. What only you and the team can do

- **Regenerate the reports after committing.** The ones in the zip are real outputs, but they were produced outside your Git repository, so they contain no commit ID.
- **Get your module reviewed by E3.** The review is not marked as done anywhere.
- **Review your teammate's module** with `docs/reviews/E2-revues.md`. The plan contradicts itself: section 1 says you review E3, sections 4.4 and 10 say E1. Ask the team.
- **Give E3 your rows for the test matrix** (end of `docs/notes/access-control.md`) and **E4 your findings** (`docs/audit/`).
- **Run the final integration** with the other five vulnerabilities. This zip covers only yours.

## 5. Understand this before the presentation

1. **The bug:** the contract stores who is an editor, but `setCriticalParameter` never checks it. An attacker with no role changes the value from 100 to 9999.
2. **The fix:** `onlyRole(EDITOR_ROLE)` on that function. The same attack is refused and the value stays at 100.
3. **Slither finds 0 problems in both versions.** It does not know who is supposed to call the function. The exploit and regression tests are the proof, not Slither. A teacher may well ask about this.
