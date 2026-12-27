# Slither : contexte d'execution (E1)

    python3 -m venv .venv
    source .venv/bin/activate
    pip install slither-analyzer==0.11.6
    bash scripts/run_slither.sh

- Vulnerable et fixed sont analyses separement. La partie fixed est produite a partir de la phase 5.
- A transmettre a E3 (qui pilote l'analyse) : les fichiers de blockchain/reports/.
- Attendu sur la version vulnerable : une alerte de type `reentrancy-eth`. A confirmer dans la sortie reelle.
- La version corrigee peut garder des alertes informatives (ex. appel bas niveau) : les expliquer.
