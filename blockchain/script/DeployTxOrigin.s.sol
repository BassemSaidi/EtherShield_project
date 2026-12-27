// SPDX-License-Identifier: MIT
pragma solidity 0.8.28;

import {Script, console2} from "forge-std/Script.sol";
import {TxOriginWallet} from "../src/vulnerable/TxOriginWallet.sol";
import {SecureOwnerRegistry} from "../src/fixed/SecureOwnerRegistry.sol";
import {TxOriginIntermediary} from "../test/helpers/TxOriginIntermediary.sol";

/// @notice Déploie les deux versions sur Anvil local uniquement.
///         Aucune clé privée : le script s'utilise avec --unlocked.
contract DeployTxOrigin is Script {
    error LocalAnvilOnly(uint256 chainId);

    function run(address owner, address payable attacker) external {
        if (block.chainid != 31337) revert LocalAnvilOnly(block.chainid);

        vm.startBroadcast(owner);
        TxOriginWallet vulnerable = new TxOriginWallet{value: 10 ether}();
        SecureOwnerRegistry fixedWallet = new SecureOwnerRegistry{value: 10 ether}(owner);
        vm.stopBroadcast();

        vm.startBroadcast(attacker);
        TxOriginIntermediary trapVulnerable = new TxOriginIntermediary(address(vulnerable), attacker);
        TxOriginIntermediary trapFixed = new TxOriginIntermediary(address(fixedWallet), attacker);
        vm.stopBroadcast();

        console2.log("VULNERABLE=%s", address(vulnerable));
        console2.log("FIXED=%s", address(fixedWallet));
        console2.log("TRAP_V=%s", address(trapVulnerable));
        console2.log("TRAP_F=%s", address(trapFixed));
    }
}
