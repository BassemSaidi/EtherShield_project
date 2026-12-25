#!/usr/bin/env bash
# Usage : bash scripts/test-access-control.sh [learning|exploit|regression|fuzz|invariant|all]
# Exécute les tests du module E2 et conserve la sortie réelle dans reports/test-results/.
set -euo pipefail
cd "$(dirname "$0")/../blockchain"
suite="${1:-all}"
if [ "$suite" = all ]; then
  status=0
  for s in learning exploit regression fuzz invariant; do
    if compgen -G "test/$s/*.t.sol" >/dev/null; then bash ../scripts/test-access-control.sh "$s" || status=1; fi
  done
  exit $status
fi
# Seuls les fichiers du module E2 sont sélectionnés, pas ceux des coéquipiers.
case "$suite" in
  learning) pattern='test/learning/MsgSenderRoles.t.sol' ;;
  exploit|regression|fuzz|invariant) pattern="test/$suite/AccessControl*.t.sol" ;;
  *) echo "Suite inconnue : $suite" >&2; exit 2 ;;
esac
compgen -G "$pattern" >/dev/null || { echo "Aucun test pour $suite dans cette phase" >&2; exit 2; }
mkdir -p reports/test-results
report="reports/test-results/access-control-$suite.txt"
{
  echo "Date UTC : $(date -u +%FT%TZ)"
  echo "Commit   : $(git rev-parse HEAD 2>/dev/null || echo 'hors dépôt Git - relancer après commit')"
  [ -z "$(git status --porcelain -- src test 2>/dev/null)" ] || echo "ATTENTION : src/ ou test/ contient des changements non commités"
  forge --version | head -2
  echo "SHA-256 des sources :"
  find $(ls -d src test 2>/dev/null) \( -name '*AccessControl*.sol' -o -name 'SecureRoleRegistry.sol' -o -name 'MsgSenderRoles.t.sol' \) | sort | xargs sha256sum
  echo "Commande : forge test --match-path '$pattern' -vv"
  echo
} > "$report"
NO_COLOR=1 forge test --match-path "$pattern" -vv 2>&1 | tee -a "$report"
