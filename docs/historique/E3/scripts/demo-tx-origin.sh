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
OWNER=0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266
ATTACKER=0x3C44CdDdB6a900fa2b585dd299e03d12FA4293BC
FRIEND=0x90F79bf6EB2c4f870365E785982E1f101E93b906

out=$(forge script script/DeployTxOrigin.s.sol --sig 'run(address,address)' "$OWNER" "$ATTACKER" \
  --rpc-url "$RPC" --broadcast --unlocked --sender "$OWNER" 2>&1) || { echo "$out"; exit 1; }
addr() { sed -n "s/.*$1=\(0x[0-9a-fA-F]*\).*/\1/p" <<<"$out" | head -1; }
VULN=$(addr VULNERABLE); FIXED=$(addr FIXED); TRAP_V=$(addr TRAP_V); TRAP_F=$(addr TRAP_F)
eth() { cast from-wei "$(cast balance "$1" --rpc-url "$RPC")" | sed 's/\.0*$//'; }
send() { cast send "$@" --unlocked --rpc-url "$RPC" 2>&1; }
check() { [ "$2" = "$3" ] && echo "   OK : $1 = $2 ETH" || { echo "   ÉCHEC : $1 = $2 (attendu $3)"; exit 1; }; }

echo "Wallet vulnérable : $VULN"; echo "Wallet corrigé    : $FIXED"
echo "1) Avant l'attaque, chaque wallet contient 10 ETH"
check vulnérable "$(eth "$VULN")" 10; check corrigé "$(eth "$FIXED")" 10
echo "2) L'owner clique sur « claimReward » du contrat piégé"
send "$TRAP_V" 'claimReward()' --from "$OWNER" | grep -E '^(status|transactionHash)'
check vulnérable "$(eth "$VULN")" 0
echo "3) Même piège contre la version corrigée"
if res=$(send "$TRAP_F" 'claimReward()' --from "$OWNER"); then echo "   ÉCHEC : l'attaque a réussi"; exit 1; fi
# 0x118cdaa7 = OwnableUnauthorizedAccount(address)
grep -qE '118cdaa7|OwnableUnauthorizedAccount' <<<"$res" || { echo "   Erreur inattendue : $res"; exit 1; }
echo "   Refusé : OwnableUnauthorizedAccount"
check corrigé "$(eth "$FIXED")" 10
echo "4) L'owner transfère lui-même 1 ETH (appel direct)"
send "$FIXED" 'transferFunds(address,uint256)' "$FRIEND" 1000000000000000000 --from "$OWNER" | grep -E '^(status|transactionHash)'
check corrigé "$(eth "$FIXED")" 9
echo "DÉMO TERMINÉE : toutes les vérifications sont passées."
