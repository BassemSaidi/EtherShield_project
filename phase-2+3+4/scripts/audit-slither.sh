#!/usr/bin/env bash
# Usage : bash scripts/audit-slither.sh vulnerable|fixed
# Audit d'équipe piloté par E3 : analyse TOUT src/vulnerable OU TOUT src/fixed,
# chacun dans un projet Foundry temporaire isolé (plan, phase 4).
set -euo pipefail
cd "$(dirname "$0")/../blockchain"
case "${1:-}" in vulnerable|fixed) ;; *) echo "Usage : $0 vulnerable|fixed" >&2; exit 2 ;; esac
dir="src/$1"
compgen -G "$dir/*.sol" >/dev/null || { echo "$dir ne contient aucun contrat dans cette phase" >&2; exit 2; }
command -v slither >/dev/null || { echo "slither introuvable : activer .venv (voir GUIDE)" >&2; exit 2; }
root=$PWD
report="$root/reports/slither-$1.txt"
mkdir -p reports
# Dossier temporaire laissé à /tmp (nettoyé par le système).
tmp=$(mktemp -d)
mkdir -p "$tmp/src"
cp -r "$dir" "$tmp/src/"; cp foundry.toml "$tmp/"; ln -s "$root/lib" "$tmp/lib"
{
  echo "Date UTC : $(date -u +%FT%TZ)"
  echo "Commit   : $(git rev-parse HEAD 2>/dev/null || echo 'hors dépôt Git - relancer après commit')"
  echo "Slither  : $(slither --version)"
  echo "Périmètre ($dir uniquement) :"
  find "$dir" -name '*.sol' | sort | xargs sha256sum
} > "$report"
cd "$tmp"
run() { # motif prouvant que l'analyse a abouti, puis commande
  local proof=$1 code=0 out; shift
  out=$(NO_COLOR=1 "$@" 2>&1) || code=$?
  printf '\n===== %s =====\n%s\n(code de sortie : %s)\n' "$*" "$out" "$code" >> "$report"
  # Slither renvoie un code non nul dès qu'il trouve une alerte : on vérifie
  # donc que l'analyse a abouti au lieu de se fier au code.
  grep -q "$proof" <<<"$out" || { cat "$report"; echo "Analyse Slither en échec" >&2; exit 1; }
}
run 'analyzed (' slither . --filter-paths lib/ --disable-color
run 'Contract ' slither . --print vars-and-auth --disable-color
run 'Contract ' slither . --print modifiers --disable-color
cat "$report"
