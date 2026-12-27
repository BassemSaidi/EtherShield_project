# Installation et Anvil local

## Outils (Ubuntu / WSL2)
    curl -L https://foundry.paradigm.xyz | bash
    source ~/.bashrc
    foundryup

## Dependance de test (une seule fois par dossier de phase)
    cd blockchain
    forge install foundry-rs/forge-std@v1.18.0 --no-git

`--no-git` evite de creer un sous-module : lib/ reste ignore par Git.

## Compiler et tester
    forge build
    forge test -vv

## Anvil (terminal separe)
    anvil --host 127.0.0.1 --port 8545
    cast chain-id --rpc-url http://127.0.0.1:8545   # attendu : 31337

Regle : Anvil local uniquement. Aucune vraie cle, aucun reseau public.
