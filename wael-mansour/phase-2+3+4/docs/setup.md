# Phase 1 - Setup (E5: Wael Mansour)

## Tools
Git, Git Bash (Windows) and Foundry (forge, anvil, cast).

## Commands
From a phase folder (phase-2+3 or later):

    forge build
    forge test -vv

## CI
`.github/workflows/tests.yml` (repository root) runs both commands on every push and pull request.

## Pull request rules
Each pull request states: goal, files changed, test command run, exact result,
known limits and reviewer name. No keys, secrets or `.env` files.
