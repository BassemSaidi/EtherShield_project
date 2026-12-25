#!/usr/bin/env bash
# Verification locale (E1). Lancer depuis la racine : bash scripts/check_local.sh
set -euo pipefail
for t in git forge anvil cast; do
  command -v "$t" >/dev/null || { echo "Outil manquant : $t"; exit 1; }
  "$t" --version | head -n 1
done
cd "$(dirname "$0")/../blockchain"
forge build
forge test -vv
