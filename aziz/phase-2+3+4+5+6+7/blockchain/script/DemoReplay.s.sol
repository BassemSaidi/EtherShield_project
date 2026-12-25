// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {Script, console} from "forge-std/Script.sol";
import {ReplayRegistry} from "../src/vulnerable/ReplayRegistry.sol";
import {SecureSignedRegistry} from "../src/fixed/SecureSignedRegistry.sol";

/// @notice Demonstration locale sur Anvil : meme attaque avant et apres correction.
contract DemoReplay is Script {
    function run() external {
        require(block.chainid == 31337, "Anvil local uniquement");

        // Comptes fictifs, crees uniquement pour la demo.
        (address alice, uint256 aliceKey) = makeAddrAndKey("alice");
        address bob = makeAddr("bob");

        vm.startBroadcast();
        ReplayRegistry vulnerable = new ReplayRegistry(alice);
        SecureSignedRegistry secure = new SecureSignedRegistry(alice);

        // 1. Contrat vulnerable : une signature, deux utilisations.
        bytes memory signature = sign(aliceKey, vulnerable.getDigest(bob, 100));
        vulnerable.claimPoints(bob, 100, signature);
        vulnerable.claimPoints(bob, 100, signature);

        // 2. Contrat corrige : la premiere utilisation est acceptee.
        uint256 deadline = block.timestamp + 1 hours;
        signature = sign(aliceKey, secure.getDigest(bob, 100, 0, deadline));
        secure.claimPoints(bob, 100, 0, deadline, signature);
        vm.stopBroadcast();

        // 3. Rejeu sur le contrat corrige : simule, car il doit echouer.
        string memory result = "ACCEPTE";
        try secure.claimPoints(bob, 100, 0, deadline, signature) {}
        catch Error(string memory reason) {
            result = reason;
        }

        console.log("Points autorises par Alice   :", uint256(100));
        console.log("Contrat vulnerable, apres rejeu :", vulnerable.points(bob));
        console.log("Contrat corrige, apres rejeu    :", secure.points(bob));
        console.log("Rejeu sur le contrat corrige    :", result);
        console.log("Adresse vulnerable :", address(vulnerable));
        console.log("Adresse corrigee   :", address(secure));
        console.log("Adresse de Bob     :", bob);
    }

    function sign(uint256 key, bytes32 digest) internal pure returns (bytes memory) {
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(key, digest);
        return abi.encodePacked(r, s, v);
    }
}