# Architecture locale (E1)

```mermaid
flowchart LR
  Dev[Poste etudiant] --> Forge[Forge : build, tests, scripts]
  Forge --> EVM[EVM de test integree]
  Forge -->|forge script| Anvil[Anvil 127.0.0.1:8545, chain 31337]
  Anvil --> V[ReentrancyVault vulnerable]
  Anvil --> S[SecureVault corrige]
  A[ReentrancyAttacker] --> V
  A --> S
```
