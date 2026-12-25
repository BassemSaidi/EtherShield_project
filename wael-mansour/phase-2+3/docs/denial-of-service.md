# Denial of Service (DenialOfServicePayout)

- Description: all recipients are paid in one loop.
- Root cause: a single failed external call reverts the whole transaction.
- Preconditions: one registered recipient refuses ETH.
- Impact: no recipient can be paid and the funds stay locked (there is no removal function).
- Severity: High (permanent blocking of funds).
- Proof: `test_exploit_oneRecipientBlocksEveryone` - Alice and Bob receive 0, contract keeps 3 ether.
- Limit: a very long list could also exceed the gas limit; this is not tested here.
