# EtherShield: Student 3 (tx.origin), all phases

`EtherShield_E3.zip` holds six folders. Each one contains everything from the phases before it.

| Folder | What it adds | Tests passing |
|---|---|---|
| `phase-2` | Notes, call diagram, team test matrix, mini-test | 2 |
| `phase-2+3` | Vulnerable wallet, trap contract, exploit test, vulnerability sheet, review checklist | 5 |
| `phase-2+3+4` | Slither script for the whole team, raw report, findings table | 5 |
| `phase-2+3+4+5` | Fixed contract, regression tests, Slither on the fixed version | 11 |
| `phase-2+3+4+5+6` | Fuzz and invariant tests, Anvil deployment, live demo, mutation check | 17 |
| `phase-2+3+4+5+6+7` | Presentation script and likely questions | 17 |

Forge counts the 3 invariants as one test, so its own totals add up to 15, not 17.

## 1. Test it (PowerShell, from the folder that contains the zip)

Extract:

```powershell
wsl -d Ubuntu -- python3 -m zipfile -e EtherShield_E3.zip /home/sbassem/projects
```

Install the libraries (needs internet):

```powershell
wsl -d Ubuntu --cd "/home/sbassem/projects/EtherShield_E3/phase-2+3+4+5+6+7" -- bash -ic "bash scripts/setup.sh"
```

Run all tests:

```powershell
wsl -d Ubuntu --cd "/home/sbassem/projects/EtherShield_E3/phase-2+3+4+5+6+7" -- bash -ic "bash scripts/test-tx-origin.sh all"
```

Run the live demo:

```powershell
wsl -d Ubuntu --cd "/home/sbassem/projects/EtherShield_E3/phase-2+3+4+5+6+7" -- bash -ic "bash scripts/demo-tx-origin.sh"
```

Put the bug back in a temporary copy. Here `[FAIL]` is the good result, and you should see `mutation DÉTECTÉE` three times:

```powershell
wsl -d Ubuntu --cd "/home/sbassem/projects/EtherShield_E3/phase-2+3+4+5+6+7" -- bash -ic "bash scripts/mutation-tx-origin.sh"
```

Yellow `warning[tx-origin]` messages during compilation are normal: the vulnerable contract is meant to be bad.

## 2. Slither (in Ubuntu, inside the phase folder)

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install slither-analyzer==0.11.6
bash scripts/audit-slither.sh vulnerable
bash scripts/audit-slither.sh fixed
```

Expected: 4 results on the vulnerable version, 2 on the fixed one.

## 3. Put it in the team repository

Once per phase, changing `P`:

```bash
P="$HOME/projects/EtherShield_E3/phase-2+3"
cd ~/projects/EtherShield
git switch main && git pull origin main
git switch -c feature/tx-origin
cp -r "$P/docs" "$P/scripts" .
mkdir -p blockchain && cp -r "$P/blockchain/src" "$P/blockchain/test" blockchain/
```

- **Test matrix:** if the team already has `docs/test-matrix.md`, this copy overwrites it. Check `git diff docs/test-matrix.md` before committing and keep both sets of rows.
- `phase-2` has no `src` folder, so leave `src` out for that one. From phase 6, also copy `blockchain/script`.
- If the repository has no `foundry.toml` yet, copy `blockchain/foundry.toml` and `.gitignore` too.

Commit the code **first**, then run the tests and audits again and commit `blockchain/reports`. That way each report records the right commit. Use a separate branch and pull request for the fix (phase 5).

## 4. What only you and the team can do

- **Get your module reviewed by E4.** The review is not marked as done anywhere.
- **Review a teammate's module** with `docs/reviews/E3-revues.md`. The plan contradicts itself: section 1 says E4, sections 4.4 and 10 say E2. The reviewer must not be the person who wrote the module.
- **You lead the team's Slither audit.** When all six modules are in the repository, run `audit-slither.sh` again and complete `docs/audit/findings-table.md`. For now it covers only tx.origin.
- **Keep the test matrix up to date.** Every row says "à faire" until its owner has run the tests in the shared repository.

## 5. Understand this before the presentation

1. **The bug:** the wallet checks `tx.origin` (who signed the transaction) instead of `msg.sender` (who is calling). The owner clicks a fake "claimReward" and the wallet goes from 10 ETH to 0.
2. **The fix:** `onlyOwner` checks `msg.sender`. The trap contract is refused, and the owner can still act directly.
3. **Slither goes from 4 alerts to 2.** The two dangerous ones disappear. The two that remain are explained in the findings table.
