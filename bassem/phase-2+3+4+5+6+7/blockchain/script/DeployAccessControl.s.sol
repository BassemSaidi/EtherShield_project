// SPDX-License-Identifier: MIT
pragma solidity 0.8.28;

import {Script, console2} from "forge-std/Script.sol";
import {AccessControlRegistry} from "../src/vulnerable/AccessControlRegistry.sol";
import {SecureRoleRegistry} from "../src/fixed/SecureRoleRegistry.sol";

/// @notice Déploie les deux versions sur Anvil local uniquement.
///         Aucune clé privée : le script s'utilise avec --unlocked.
contract DeployAccessControl is Script {
    error LocalAnvilOnly(uint256 chainId);

    function run(address editor) external {
        if (block.chainid != 31337) revert LocalAnvilOnly(block.chainid);

        vm.startBroadcast();
        AccessControlRegistry vulnerable = new AccessControlRegistry(100);
        vulnerable.setEditor(editor, true);
        SecureRoleRegistry fixedRegistry = new SecureRoleRegistry(msg.sender, 100);
        fixedRegistry.grantRole(fixedRegistry.EDITOR_ROLE(), editor);
        vm.stopBroadcast();

        console2.log("VULNERABLE=%s", address(vulnerable));
        console2.log("FIXED=%s", address(fixedRegistry));
    }
}
