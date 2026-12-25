#!/usr/bin/env bash
# Démonstration live sur Anvil : même attaque contre les deux versions.
# Utilise l'Anvil déjà lancé sur 127.0.0.1:$PORT, sinon en démarre un temporaire.
set -euo pipefail
cd "$(dirname "$0")/../blockchain"
PORT="${PORT:-8545}"; RPC="http://127.0.0.1:$PORT"
if ! cast chain-id --rpc-url "$RPC" >/dev/null 2>&1; then
  anvil --host 127.0.0.1 --port "$PORT" --chain-id 31337 --silent & anvil_pid=$!
  trap 'kill $anvil_pid 2>/dev/null || true' EXIT
  for _ in $(seq 50); do cast chain-id --rpc-url "$RPC" >/dev/null 2>&1 && break; sleep 0.1; done
fi
[ "$(cast chain-id --rpc-url "$RPC")" = 31337 ] || { echo "Refus : pas un Anvil local (31337)" >&2; exit 1; }

# Adresses publiques par défaut d'Anvil, déverrouillées localement.
ADMIN=0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266
EDITOR=0x70997970C51812dc3A010C7d01b50e0d17dc79C8
ATTACKER=0x3C44CdDdB6a900fa2b585dd299e03d12FA4293BC

out=$(forge script script/DeployAccessControl.s.sol --sig 'run(address)' "$EDITOR" \
  --rpc-url "$RPC" --broadcast --unlocked --sender "$ADMIN" 2>&1) || { echo "$out"; exit 1; }
VULN=$(sed -n 's/.*VULNERABLE=\(0x[0-9a-fA-F]*\).*/\1/p' <<<"$out" | head -1)
FIXED=$(sed -n 's/.*FIXED=\(0x[0-9a-fA-F]*\).*/\1/p' <<<"$out" | head -1)
value() { cast call "$1" 'criticalParameter()(uint256)' --rpc-url "$RPC" | awk '{print $1}'; }
send() { cast send "$2" 'setCriticalParameter(uint256)' "$3" --from "$1" --unlocked --rpc-url "$RPC" 2>&1; }
check() { [ "$2" = "$3" ] && echo "   OK : $1 = $2" || { echo "   ÉCHEC : $1 = $2 (attendu $3)"; exit 1; }; }
refused() { # 0xe2517d3f = AccessControlUnauthorizedAccount(address,bytes32)
  grep -qE 'e2517d3f|AccessControlUnauthorizedAccount' <<<"$1" || { echo "   Erreur inattendue : $1"; exit 1; }
  echo "   Refusé : AccessControlUnauthorizedAccount"
}

echo "Vulnérable : $VULN"; echo "Corrigé    : $FIXED"
echo "1) Vulnérable, avant attaque";           check valeur "$(value "$VULN")" 100
echo "2) L'attaquant (sans rôle) écrit 9999";  send "$ATTACKER" "$VULN" 9999 | grep -E '^(status|transactionHash)'
check valeur "$(value "$VULN")" 9999
echo "3) Même attaque sur la version corrigée"
if res=$(send "$ATTACKER" "$FIXED" 9999); then echo "   ÉCHEC : l'attaque a réussi"; exit 1; fi
refused "$res"; check valeur "$(value "$FIXED")" 100
echo "4) L'editor légitime écrit 150";         send "$EDITOR" "$FIXED" 150 | grep -E '^(status|transactionHash)'
check valeur "$(value "$FIXED")" 150
echo "5) L'admin révoque l'editor, qui réessaie"
cast send "$FIXED" 'revokeRole(bytes32,address)' "$(cast keccak EDITOR_ROLE)" "$EDITOR" --from "$ADMIN" --unlocked --rpc-url "$RPC" | grep -E '^status'
if res=$(send "$EDITOR" "$FIXED" 777); then echo "   ÉCHEC : editor révoqué accepté"; exit 1; fi
refused "$res"; check valeur "$(value "$FIXED")" 150
echo "DÉMO TERMINÉE : toutes les vérifications sont passées."
