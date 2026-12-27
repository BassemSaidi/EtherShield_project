// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {Test} from "forge-std/Test.sol";
import {SecureSignedRegistry} from "../../src/fixed/SecureSignedRegistry.sol";

/// Forge appelle ces fonctions au hasard, dans n'importe quel ordre.
contract ReplayHandler is Test {
    SecureSignedRegistry public registry;
    address public bob = makeAddr("bob");
    uint256 aliceKey;

    uint256 public authorizedPoints; // total autorise par Alice
    uint256 public signaturesUsed; // nombre de signatures acceptees
    uint256 public successfulReplays; // doit toujours rester a 0

    uint256 lastAmount;
    uint256 lastNonce;
    uint256 lastDeadline;
    bytes lastSignature;

    constructor(SecureSignedRegistry registry_, uint256 aliceKey_) {
        registry = registry_;
        aliceKey = aliceKey_;
    }

    /// Usage normal : Alice signe, Bob utilise la signature.
    function claim(uint256 amount) external {
        lastAmount = bound(amount, 1, 1000);
        lastNonce = registry.nonces(bob);
        lastDeadline = block.timestamp + 1 hours;
        (uint8 v, bytes32 r, bytes32 s) =
            vm.sign(aliceKey, registry.getDigest(bob, lastAmount, lastNonce, lastDeadline));
        lastSignature = abi.encodePacked(r, s, v);

        registry.claimPoints(bob, lastAmount, lastNonce, lastDeadline, lastSignature);
        authorizedPoints += lastAmount;
        signaturesUsed++;
    }

    /// Attaque : Bob rejoue la derniere signature.
    function replay() external {
        if (signaturesUsed == 0) return;
        try registry.claimPoints(bob, lastAmount, lastNonce, lastDeadline, lastSignature) {
            successfulReplays++;
        } catch {}
    }
}

contract SignatureReplayInvariantTest is Test {
    SecureSignedRegistry registry;
    ReplayHandler handler;

    function setUp() public {
        (address alice, uint256 aliceKey) = makeAddrAndKey("alice");
        registry = new SecureSignedRegistry(alice);
        handler = new ReplayHandler(registry, aliceKey);
        targetContract(address(handler));
    }

    /// Bob n'a jamais plus de points que ce qu'Alice a autorise.
    function invariant_PointsEqualAuthorized() public view {
        assertEq(registry.points(handler.bob()), handler.authorizedPoints());
    }

    /// Le nonce est egal au nombre de signatures utilisees.
    function invariant_NonceEqualsSignaturesUsed() public view {
        assertEq(registry.nonces(handler.bob()), handler.signaturesUsed());
    }

    /// Aucun rejeu ne reussit.
    function invariant_NoReplaySucceeds() public view {
        assertEq(handler.successfulReplays(), 0);
    }
}