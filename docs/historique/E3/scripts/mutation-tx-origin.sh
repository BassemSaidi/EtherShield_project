#!/usr/bin/env bash
# Contrôle de la qualité des tests : on remet tx.origin dans une COPIE
# temporaire. Les suites regression, fuzz et invariant doivent alors échouer.
set -euo pipefail
cd "$(dirname "$0")/../blockchain"
root=$PWD; tmp=$(mktemp -d)
cp -r src test foundry.toml "$tmp/"; ln -s "$root/lib" "$tmp/lib"; cd "$tmp"
sed -i "s/ external onlyOwner {/ external { require(tx.origin == owner());/" src/fixed/SecureOwnerRegistry.sol
! cmp -s src/fixed/SecureOwnerRegistry.sol "$root/src/fixed/SecureOwnerRegistry.sol" || { echo "Mutation non appliquée" >&2; exit 1; }
forge build >/dev/null
report="$root/reports/test-results/tx-origin-mutation.txt"; mkdir -p "$(dirname "$report")"
echo "Mutation : onlyOwner remplacé par tx.origin == owner() (copie temporaire). Échecs ATTENDUS." > "$report"
bad=0
for s in regression fuzz invariant; do
  out=$(NO_COLOR=1 forge test --match-path "test/$s/TxOrigin*.t.sol" 2>&1) && code=0 || code=$?
  if [ $code -ne 0 ] && grep -q '^\[FAIL' <<<"$out"; then
    { echo "$s : mutation DÉTECTÉE"; grep -E '^\[FAIL' <<<"$out" | sort -u | cut -c1-200; } >> "$report"
  else echo "$s : mutation NON détectée" >> "$report"; bad=1; fi
done
cat "$report"; exit $bad
