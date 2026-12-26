// SPDX-License-Identifier: MIT
pragma solidity 0.8.28;

import {Test} from "forge-std/Test.sol";
import {SecureVault} from "../../src/fixed/SecureVault.sol";

contract VaultHandler is Test {
    SecureVault public vault;
    address[3] public actors;
    uint256 public totalIn;
    uint256 public totalOut;

    constructor(SecureVault _vault) {
        vault = _vault;
        actors = [makeAddr("a"), makeAddr("b"), makeAddr("c")];
    }

    function deposit(uint256 seed, uint256 amount) external {
        address actor = actors[seed % 3];
        amount = bound(amount, 1, 100 ether);
        vm.deal(actor, actor.balance + amount);
        vm.prank(actor);
        vault.deposit{value: amount}();
        totalIn += amount;
    }

    function withdraw(uint256 seed) external {
        address actor = actors[seed % 3];
        uint256 credit = vault.credits(actor);
        if (credit == 0) return;
        uint256 before = actor.balance;
        vm.prank(actor);
        vault.withdraw();
        assertEq(actor.balance - before, credit); // jamais plus que le credit
        totalOut += credit;
    }

    function sumCredits() external view returns (uint256 s) {
        for (uint256 i; i < 3; i++) s += vault.credits(actors[i]);
    }
}

contract SecureVaultInvariantTest is Test {
    SecureVault vault;
    VaultHandler handler;

    function setUp() public {
        vault = new SecureVault();
        handler = new VaultHandler(vault);
        targetContract(address(handler));
    }

    function invariant_BalanceEqualsCredits() public view {
        assertEq(address(vault).balance, handler.sumCredits());
    }

    function invariant_Accounting() public view {
        assertEq(address(vault).balance, handler.totalIn() - handler.totalOut());
    }
}
