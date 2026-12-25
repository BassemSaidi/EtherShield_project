# Demo live Reentrancy sur Anvil

Terminal 1 : `anvil`

Terminal 2 :

    cd blockchain
    forge script script/DemoReentrancy.s.sol --rpc-url http://127.0.0.1:8545 --broadcast --unlocked

Attendu : vault vulnerable 0 ETH / attaquant 11 ETH ; vault corrige 10 ETH / attaquant 1 ETH.

Verifier sur la chaine avec les adresses affichees :

    cast balance <ADRESSE> --ether --rpc-url http://127.0.0.1:8545

Redemarrer Anvil avant chaque repetition. Ne pas commiter broadcast/.
