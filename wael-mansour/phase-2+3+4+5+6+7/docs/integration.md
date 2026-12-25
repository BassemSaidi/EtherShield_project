# Phase 6 - Fuzzing, invariant and integration

- `testFuzz_revealOnlyInWindow`: random time, account and salt.
- `invariant_balanceMatchesCredits`: contract balance equals the sum of credits.
- CI runs `forge build` and `forge test` on each phase folder.

Integration status: only the E5 module is covered. The other five modules are not
integrated because their code was not available in the repository.
