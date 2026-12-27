#!/usr/bin/env bash
# Analyse separee vulnerable / fixed. Prerequis : pip install slither-analyzer
# Lancer depuis la racine : bash scripts/run_slither.sh
set -uo pipefail
cd "$(dirname "$0")/../blockchain"
mkdir -p reports

run() {
  src="$1"; out="$2"
  [ -f "$src" ] || { echo "Absent pour l'instant : $src"; return; }
  {
    echo "commit: $(git rev-parse HEAD 2>/dev/null || echo inconnu)"
    echo "slither: $(slither --version)"
    echo "commande: slither $src"
    slither "$src"
  } > "$out" 2>&1
  echo "Ecrit : $out (a relire ; un code retour non nul est normal s'il y a des alertes)"
}

run src/vulnerable/ReentrancyVault.sol reports/slither-reentrancy-vulnerable.txt
run src/fixed/SecureVault.sol reports/slither-reentrancy-fixed.txt
