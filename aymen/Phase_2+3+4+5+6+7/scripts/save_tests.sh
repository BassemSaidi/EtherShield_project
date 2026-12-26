#!/usr/bin/env bash
# Enregistre les sorties des tests dans blockchain/reports/test-results/.
# Lancer depuis la racine : bash scripts/save_tests.sh
set -uo pipefail
cd "$(dirname "$0")/../blockchain"
mkdir -p reports/test-results
status=0

run() {
  out="reports/test-results/$1"; shift
  {
    echo "commit: $(git rev-parse HEAD 2>/dev/null || echo inconnu)"
    echo "forge: $(forge --version | head -n 1)"
    echo "commande: $*"
    echo
    "$@"
  } > "$out" 2>&1 || { status=1; echo "ECHEC, lire : $out"; return; }
  echo "Ecrit : $out"
}

run reentrancy-exploit.txt forge test --match-path test/exploit/Reentrancy.t.sol -vv
run reentrancy-regression.txt forge test --match-path test/regression/SecureVault.t.sol -vv
run reentrancy-all.txt forge test -vv
exit $status
