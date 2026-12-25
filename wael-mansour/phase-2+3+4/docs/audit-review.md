# Phase 4 - Audit of the E5 contracts (Slither 0.11.6)

Scope: Wael Mansour's four contracts only. Other modules were not reviewed.
Audited commit: ae5855e (vulnerable), fixed contracts as committed in phase 5.

Command: `slither . --filter-paths "test|src/fixed"` (or `"test|src/vulnerable"`), raw output in reports/.

| Contract | Finding | Severity | Status and reason |
|---|---|---|---|
| DenialOfServicePayout | calls-loop | High | Confirmed. One failing call blocks the batch (exploit test). |
| DenialOfServicePayout | reentrancy-eth | Low | Slither rates it higher. `owed` is zeroed before the call, so no double payment was found. A re-entrant `addRecipient` is owner only. Not tested. |
| DenialOfServicePayout | low-level-calls | Info | Intentional. The return value is checked. |
| DenialOfServicePayout | cache-array-length | Info | Gas optimisation, not a security issue. |
| SecureCommitReveal | timestamp (commit, reveal) | Low | Accepted. A block producer can shift the time slightly; lab windows are 1 hour. |
| SecurePullPayments | low-level-calls | Info | Intentional. State updated first, return value checked. |

## Not detected
Slither reported nothing about ordering in FrontRunningSale. It is a design flaw,
shown by the exploit test.
