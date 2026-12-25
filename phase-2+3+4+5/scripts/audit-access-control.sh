#!/usr/bin/env bash
# Usage : bash scripts/audit-access-control.sh vulnerable|fixed
# Analyse UN SEUL contrat dans un projet Foundry temporaire : les deux versions
# sont ainsi auditées séparément, comme le demande le plan (phase 4).
set -euo pipefail
cd "$(dirname "$0")/../blockchain"
case "${1:-}" in
  vulnerable) file=src/vulnerable/AccessControlRegistry.sol; name=AccessControlRegistry ;;
  fixed)      file=src/fixed/SecureRoleRegistry.sol; name=SecureRoleRegistry ;;
  *) echo "Usage : $0 vulnerable|fixed" >&2; exit 2 ;;
esac
[ -f "$file" ] || { echo "$file absent dans cette phase" >&2; exit 2; }
command -v slither >/dev/null || { echo "slither introuvable : activer .venv (voir GUIDE)" >&2; exit 2; }
root=$PWD
report="$root/reports/slither-access-control-$1.txt"
mkdir -p reports
# Dossier temporaire laissé à /tmp (nettoyé par le système).
tmp=$(mktemp -d)
mkdir -p "$tmp/$(dirname "$file")"
cp "$file" "$tmp/$file"; cp foundry.toml "$tmp/"; ln -s "$root/lib" "$tmp/lib"
{
  echo "Date UTC : $(date -u +%FT%TZ)"
  echo "Commit   : $(git rev-parse HEAD 2>/dev/null || echo 'hors dépôt Git - relancer après commit')"
  echo "Slither  : $(slither --version)"
  echo "Source   : $(sha256sum "$file")"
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
run "Contract $name" slither . --print vars-and-auth --disable-color
run "Contract $name" slither . --print modifiers --disable-color
cat "$report"
