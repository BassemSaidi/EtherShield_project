// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {Test} from "forge-std/Test.sol";
import {SecureSignedRegistry} from "../../src/fixed/SecureSignedRegistry.sol";

contract SignatureReplayRegressionTest is Test {
    SecureSignedRegistry registry;
    address alice;
    uint256 aliceKey;
    address bob = makeAddr("bob");
    uint256 deadline;

    function setUp() public {
        (alice, aliceKey) = makeAddrAndKey("alice");
        registry = new SecureSignedRegistry(alice);
        deadline = block.timestamp + 1 hours;
    }

    function sign(uint256 key, uint256 amount, uint256 nonce) internal view returns (bytes memory) {
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(key, registry.getDigest(bob, amount, nonce, deadline));
        return abi.encodePacked(r, s, v);
    }

    /// Usage normal : la premiere utilisation fonctionne.
    function test_FirstUse_IsAccepted() public {
        registry.claimPoints(bob, 100, 0, deadline, sign(aliceKey, 100, 0));

        assertEq(registry.points(bob), 100);
        assertEq(registry.nonces(bob), 1);
    }

    /// Usage normal : une nouvelle signature d'Alice fonctionne.
    function test_NewSignature_IsAccepted() public {
        registry.claimPoints(bob, 100, 0, deadline, sign(aliceKey, 100, 0));
        registry.claimPoints(bob, 50, 1, deadline, sign(aliceKey, 50, 1));

        assertEq(registry.points(bob), 150);
    }

    /// Meme attaque que dans la phase 3 : elle est maintenant bloquee.
    function test_Replay_IsRejected() public {
        bytes memory signature = sign(aliceKey, 100, 0);
        registry.claimPoints(bob, 100, 0, deadline, signature);

        vm.expectRevert("Nonce invalide");
        registry.claimPoints(bob, 100, 0, deadline, signature);

        assertEq(registry.points(bob), 100);
    }

    /// Bob change le nonce : la signature ne correspond plus.
    function test_ReplayWithNewNonce_IsRejected() public {
        bytes memory signature = sign(aliceKey, 100, 0);
        registry.claimPoints(bob, 100, 0, deadline, signature);

        vm.expectRevert("Signature invalide");
        registry.claimPoints(bob, 100, 1, deadline, signature);
    }

    function test_ExpiredSignature_IsRejected() public {
        bytes memory signature = sign(aliceKey, 100, 0);
        vm.warp(deadline + 1);

        vm.expectRevert("Signature expiree");
        registry.claimPoints(bob, 100, 0, deadline, signature);
    }

    function test_WrongSigner_IsRejected() public {
        (, uint256 bobKey) = makeAddrAndKey("bob");
        bytes memory signature = sign(bobKey, 100, 0);

        vm.expectRevert("Signature invalide");
        registry.claimPoints(bob, 100, 0, deadline, signature);
    }

    /// Bob change le montant apres la signature.
    function test_ModifiedAmount_IsRejected() public {
        bytes memory signature = sign(aliceKey, 100, 0);

        vm.expectRevert("Signature invalide");
        registry.claimPoints(bob, 1000, 0, deadline, signature);
    }

    function test_OtherContract_IsRejected() public {
        bytes memory signature = sign(aliceKey, 100, 0);
        SecureSignedRegistry other = new SecureSignedRegistry(alice);

        vm.expectRevert("Signature invalide");
        other.claimPoints(bob, 100, 0, deadline, signature);
    }

    function test_OtherChain_IsRejected() public {
        bytes memory signature = sign(aliceKey, 100, 0);
        vm.chainId(999);

        vm.expectRevert("Signature invalide");
        registry.claimPoints(bob, 100, 0, deadline, signature);
    }
}