// SPDX-License-Identifier: MIT
pragma solidity 0.8.28;

import {Test} from "forge-std/Test.sol";
import {SecureVault} from "../../src/fixed/SecureVault.sol";
import {ReentrancyAttacker, IVaultLike} from "../helpers/ReentrancyAttacker.sol";

contract SecureVaultFuzzTest is Test {
    function testFuzz_DepositThenWithdraw(uint96 amount) public {
        vm.assume(amount > 0);
        SecureVault vault = new SecureVault();
        address user = makeAddr("user");
        vm.deal(user, amount);

        vm.startPrank(user);
        vault.deposit{value: amount}();
        vault.withdraw();
        vm.stopPrank();

        assertEq(user.balance, amount);
        assertEq(vault.credits(user), 0);
    }

    function testFuzz_AttackerGetsOnlyItsStake(uint256 stake, uint256 n) public {
        stake = bound(stake, 0.01 ether, 10 ether);
        n = bound(n, 1, 20);
        SecureVault vault = new SecureVault();
        address victim = makeAddr("victim");
        vm.deal(victim, stake * n);
        vm.prank(victim);
        vault.deposit{value: stake * n}();

        ReentrancyAttacker attacker = new ReentrancyAttacker(IVaultLike(address(vault)));
        vm.deal(address(this), stake);
        attacker.attack{value: stake}();

        assertEq(address(attacker).balance, stake);
        assertEq(address(vault).balance, stake * n);
    }
}
