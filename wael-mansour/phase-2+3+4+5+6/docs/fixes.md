# Phase 5 - Fixes

## Front-running -> SecureCommitReveal
Rule: a player can only reveal an answer they committed to before reveals started.
The hash includes the player, the contract and the chain ID, so copying it is useless.
Limits: between two honest players who both committed, reveal order still decides.
A short or guessable code could be found from `codeHash`. A player who knows the code
and commits in time can also compete.

## Denial of Service -> SecurePullPayments
Rule: one recipient's failure must not affect another's payment.
Limits: a recipient that always refuses keeps its own credit locked in the contract.
