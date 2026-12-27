// SPDX-License-Identifier: MIT
pragma solidity 0.8.28;

import {Script, console2} from "forge-std/Script.sol";
import {ReentrancyVault} from "../src/vulnerable/ReentrancyVault.sol";
import {SecureVault} from "../src/fixed/SecureVault.sol";
import {ReentrancyAttacker, IVaultLike} from "../test/helpers/ReentrancyAttacker.sol";

/// @notice Deploiement + demonstration sur Anvil uniquement (comptes de test publics).
contract DemoReentrancy is Script {
    address constant VICTIM = 0x70997970C51812dc3A010C7d01b50e0d17dc79C8;
    address constant ATTACKER = 0x3C44CdDdB6a900fa2b585dd299e03d12FA4293BC;

    function run() external {
        require(block.chainid == 31337, "Anvil local uniquement");

        vm.startBroadcast(VICTIM);
        ReentrancyVault weak = new ReentrancyVault();
        SecureVault safe = new SecureVault();
        weak.deposit{value: 10 ether}();
        safe.deposit{value: 10 ether}();
        vm.stopBroadcast();

        vm.startBroadcast(ATTACKER);
        ReentrancyAttacker a1 = new ReentrancyAttacker(IVaultLike(address(weak)));
        a1.attack{value: 1 ether}();
        ReentrancyAttacker a2 = new ReentrancyAttacker(IVaultLike(address(safe)));
        a2.attack{value: 1 ether}();
        vm.stopBroadcast();

        console2.log("Vault vulnerable :", address(weak));
        console2.log("  solde vault    :", address(weak).balance);
        console2.log("  solde attaquant:", address(a1).balance);
        console2.log("Vault corrige    :", address(safe));
        console2.log("  solde vault    :", address(safe).balance);
        console2.log("  solde attaquant:", address(a2).balance);
    }
}
