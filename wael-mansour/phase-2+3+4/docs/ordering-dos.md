# Phase 2 - Transaction ordering and Denial of Service

## Transaction ordering (front-running / MEV)
Pending transactions can be seen before they are included in a block, and whoever
builds the block chooses their order. If the result of a function depends on who
arrives first, someone who copies a pending transaction can get ahead of its author.

Lab scenario (non-financial): the first account to submit the correct code becomes
the winner. Alice sends the code; Mallory sees it, copies it and is executed first.

Defence: commit-reveal. Players first publish a hash bound to their account, the
contract and the chain. They reveal the code only after commits are closed.

## Denial of Service by external call
A loop that pays several accounts in one transaction fails entirely if one of the
calls fails and the failure reverts the transaction.

Lab scenario: one recipient contract refuses ETH, so nobody gets paid.

Defence: pull payments. Each recipient has a separate credit and withdraws it.

## Actors
| Scenario | Legitimate | Attacker | Property violated |
|---|---|---|---|
| Ordering | Alice | Mallory | The solver should be the winner |
| DoS | Alice, Bob | Refusing contract | One recipient must not block the others |
