#!/usr/bin/env bash
# Local DoS demo on Anvil. No private keys: Anvil's unlocked test accounts only.
set -euo pipefail
cd "$(dirname "$0")/../blockchain"
export NO_COLOR=1 FOUNDRY_LINT_LINT_ON_BUILD=false
RPC=http://127.0.0.1:8545

if cast chain-id --rpc-url $RPC >/dev/null 2>&1; then
  echo "A node is already running on $RPC. Stop it first."; exit 1
fi
anvil --silent &
ANVIL=$!
trap 'kill $ANVIL 2>/dev/null || true; echo "Anvil stopped."' EXIT
for _ in $(seq 1 30); do cast chain-id --rpc-url $RPC >/dev/null 2>&1 && break; sleep 1; done

CHAIN=$(cast chain-id --rpc-url $RPC | tr -d '\r')
[ "$CHAIN" = "31337" ] || { echo "Refused: chain ID $CHAIN is not 31337."; exit 1; }
echo "Chain ID: $CHAIN"

forge build >/dev/null

mapfile -t ACC < <(cast rpc eth_accounts --rpc-url $RPC | tr -d '[]"\r' | tr ',' '\n')
OWNER=${ACC[0]}; ALICE=${ACC[1]}; BOB=${ACC[2]}

deploy() {
  forge create "$1" --rpc-url $RPC --unlocked --from $OWNER --broadcast | tr -d '\r' | awk '/Deployed to:/ {print $3}'
}
send() { cast send --rpc-url $RPC --unlocked "$@" >/dev/null; }
balance() { cast balance "$1" --ether --rpc-url $RPC; }
owed() { cast call "$1" "owed(address)(uint256)" "$2" --rpc-url $RPC; }

REFUSER=$(deploy test/Vm.sol:RejectingReceiver)
echo "Refusing recipient: $REFUSER"

echo; echo "=== 1. Vulnerable version: DenialOfServicePayout ==="
V=$(deploy src/vulnerable/DenialOfServicePayout.sol:DenialOfServicePayout)
echo "Deployed: $V"
for r in $ALICE $REFUSER $BOB; do
  send --from $OWNER --value 1ether $V "addRecipient(address)" $r
done
echo "Before payAll: Alice=$(balance $ALICE) Bob=$(balance $BOB) contract=$(balance $V)"
if OUT=$(cast send --rpc-url $RPC --unlocked --from $OWNER $V "payAll()" 2>&1); then
  echo "UNEXPECTED: payAll succeeded"; exit 1
fi
echo "payAll FAILED as expected:"; echo "$OUT" | head -3
echo "After payAll:  Alice=$(balance $ALICE) Bob=$(balance $BOB) contract=$(balance $V)"

echo; echo "=== 2. Fixed version: SecurePullPayments ==="
S=$(deploy src/fixed/SecurePullPayments.sol:SecurePullPayments)
echo "Deployed: $S"
for r in $ALICE $REFUSER $BOB; do
  send --from $OWNER --value 1ether $S "addRecipient(address)" $r
done
if OUT=$(cast call --rpc-url $RPC --from $REFUSER $S "withdraw()" 2>&1); then
  echo "UNEXPECTED: the refusing recipient could withdraw"; exit 1
fi
echo "Refuser withdraw (simulated call) FAILS:"; echo "$OUT" | head -3
echo "Before: Alice=$(balance $ALICE) Bob=$(balance $BOB) contract=$(balance $S)"
send --from $ALICE $S "withdraw()"
send --from $BOB $S "withdraw()"
echo "After:  Alice=$(balance $ALICE) Bob=$(balance $BOB) contract=$(balance $S)"
echo "Credit still owed to the refuser (wei): $(owed $S $REFUSER)"
echo; echo "RESULT: one refusing recipient no longer blocks the others."
