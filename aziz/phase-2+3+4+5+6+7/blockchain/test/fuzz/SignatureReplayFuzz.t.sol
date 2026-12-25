// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {Test} from "forge-std/Test.sol";
import {SecureSignedRegistry} from "../../src/fixed/SecureSignedRegistry.sol";

/// Forge remplace les parametres par des valeurs aleatoires (256 essais par test).
contract SignatureReplayFuzzTest is Test {
    SecureSignedRegistry registry;
    address alice;
    uint256 aliceKey;

    function setUp() public {
        (alice, aliceKey) = makeAddrAndKey("alice");
        registry = new SecureSignedRegistry(alice);
        vm.warp(1_000_000);
    }

    function sign(uint256 key, address account, uint256 amount, uint256 nonce, uint256 deadline)
        internal
        view
        returns (bytes memory)
    {
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(key, registry.getDigest(account, amount, nonce, deadline));
        return abi.encodePacked(r, s, v);
    }

    /// Quels que soient le compte et le montant, le rejeu est refuse.
    function testFuzz_SignatureWorksOnlyOnce(address account, uint256 amount, uint256 deadline) public {
        deadline = bound(deadline, block.timestamp, type(uint256).max);
        bytes memory signature = sign(aliceKey, account, amount, 0, deadline);

        registry.claimPoints(account, amount, 0, deadline, signature);
        vm.expectRevert("Nonce invalide");
        registry.claimPoints(account, amount, 0, deadline, signature);

        assertEq(registry.points(account), amount);
        assertEq(registry.nonces(account), 1);
    }

    /// Une signature expiree est toujours refusee.
    function testFuzz_ExpiredIsRejected(address account, uint256 amount, uint256 deadline) public {
        deadline = bound(deadline, 0, block.timestamp - 1);
        bytes memory signature = sign(aliceKey, account, amount, 0, deadline);

        vm.expectRevert("Signature expiree");
        registry.claimPoints(account, amount, 0, deadline, signature);
    }

    /// Un nonce different de celui attendu est toujours refuse.
    function testFuzz_WrongNonceIsRejected(address account, uint256 amount, uint256 nonce) public {
        nonce = bound(nonce, 1, type(uint256).max);
        uint256 deadline = block.timestamp + 1 hours;
        bytes memory signature = sign(aliceKey, account, amount, nonce, deadline);

        vm.expectRevert("Nonce invalide");
        registry.claimPoints(account, amount, nonce, deadline, signature);
    }

    /// Une cle differente de celle d'Alice est toujours refusee.
    function testFuzz_WrongSignerIsRejected(uint256 otherKey, address account, uint256 amount) public {
        otherKey = boundPrivateKey(otherKey);
        vm.assume(vm.addr(otherKey) != alice);
        uint256 deadline = block.timestamp + 1 hours;
        bytes memory signature = sign(otherKey, account, amount, 0, deadline);

        vm.expectRevert("Signature invalide");
        registry.claimPoints(account, amount, 0, deadline, signature);
    }

    /// Un montant modifie apres la signature est toujours refuse.
    function testFuzz_ModifiedAmountIsRejected(address account, uint256 signedAmount, uint256 sentAmount) public {
        vm.assume(signedAmount != sentAmount);
        uint256 deadline = block.timestamp + 1 hours;
        bytes memory signature = sign(aliceKey, account, signedAmount, 0, deadline);

        vm.expectRevert("Signature invalide");
        registry.claimPoints(account, sentAmount, 0, deadline, signature);
    }
}