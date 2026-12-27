// SPDX-License-Identifier: MIT
pragma solidity 0.8.28;

import {Test} from "forge-std/Test.sol";
import {SecureVault} from "../../src/fixed/SecureVault.sol";
import {ReentrancyAttacker, IVaultLike} from "../helpers/ReentrancyAttacker.sol";

contract SecureVaultTest is Test {
    SecureVault vault;
    address victim = makeAddr("victim");

    function setUp() public {
        vault = new SecureVault();
        vm.deal(victim, 10 ether);
        vm.prank(victim);
        vault.deposit{value: 10 ether}();
    }

    function test_ReentrancyIsBlocked() public {
        ReentrancyAttacker attacker = new ReentrancyAttacker(IVaultLike(address(vault)));
        attacker.attack{value: 1 ether}();

        assertEq(attacker.blockedReentries(), 1);
        assertEq(address(attacker).balance, 1 ether, "seulement sa mise");
        assertEq(address(vault).balance, 10 ether);
        assertEq(vault.credits(victim), 10 ether);
    }

    function test_NormalWithdrawStillWorks() public {
        vm.prank(victim);
        vault.withdraw();
        assertEq(victim.balance, 10 ether);
        assertEq(vault.credits(victim), 0);
        assertEq(address(vault).balance, 0);
    }

    function test_CannotWithdrawTwice() public {
        vm.startPrank(victim);
        vault.withdraw();
        vm.expectRevert(SecureVault.NothingToWithdraw.selector);
        vault.withdraw();
        vm.stopPrank();
    }
}
