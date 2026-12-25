# Front-running (FrontRunningSale)

- Description: the first account to submit the right code wins.
- Root cause: the answer is public while pending and the result depends on ordering.
- Preconditions: attacker sees the pending transaction and gets ordered first.
- Impact: the legitimate solver loses the ticket.
- Severity: Medium (unfair result, no funds held by the contract).
- Proof: `test_exploit_copiedTransactionWins` - winner is Mallory, Alice is rejected.
- Limit: the test simulates the ordering by calling in that order; it does not run a real mempool.
