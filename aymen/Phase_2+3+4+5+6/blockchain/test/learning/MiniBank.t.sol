// SPDX-License-Identifier: MIT
pragma solidity 0.8.28;

import {Test} from "forge-std/Test.sol";
import {MiniBank} from "../../src/learning/MiniBank.sol";

contract MiniBankTest is Test {
    MiniBank bank;
    address alice = makeAddr("alice");

    function setUp() public {
        bank = new MiniBank();
        vm.deal(alice, 5 ether);
    }

    function test_DepositAndWithdraw() public {
        vm.startPrank(alice);
        bank.deposit{value: 2 ether}();
        bank.withdraw(1 ether);
        vm.stopPrank();
        assertEq(bank.balances(alice), 1 ether);
        assertEq(address(bank).balance, 1 ether);
        assertEq(alice.balance, 4 ether);
    }

    function test_CannotWithdrawMoreThanBalance() public {
        vm.prank(alice);
        vm.expectRevert(bytes("solde insuffisant"));
        bank.withdraw(1 ether);
    }
}
