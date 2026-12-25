# Phase 7 - Demo and presentation (E5)

## Talk (about 4 minutes)
1. Front-running: Alice sends the code, Mallory copies it and is executed first.
2. Fix: commit-reveal. The commitment is tied to the player's address.
3. DoS: one recipient refuses ETH, so `payAll` reverts for everyone.
4. Fix: pull payments. Each one withdraws alone.
5. Slither: found the loop call, did not report the ordering flaw.
6. Limits: see `docs/fixes.md`.

## Demo: tests (from the last phase folder)
    forge test --match-path "test/exploit/*.t.sol" -vv
    forge test --match-path "test/regression/*.t.sol" -vv

## Demo: local deployment on Anvil
Terminal 1:

    anvil

Terminal 2 (from the last phase folder; the address below is Anvil's public test account):

    forge create src/vulnerable/DenialOfServicePayout.sol:DenialOfServicePayout --rpc-url http://127.0.0.1:8545 --unlocked --from 0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266 --broadcast
