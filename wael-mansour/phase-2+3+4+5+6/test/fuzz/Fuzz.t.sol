// SPDX-License-Identifier: MIT
pragma solidity 0.8.28;

import {Base} from "../Vm.sol";
import {SecureCommitReveal} from "../../src/fixed/SecureCommitReveal.sol";
import {SecurePullPayments} from "../../src/fixed/SecurePullPayments.sol";

contract CommitRevealFuzzTest is Base {
    // At any time, only the committed player can win, and only in the window.
    function testFuzz_revealOnlyInWindow(uint256 time, address other, bytes32 salt) public {
        if (other == ALICE) return;
        SecureCommitReveal game = new SecureCommitReveal(keccak256("code"), 100, 100);
        bytes32 c = game.makeCommitment("code", salt, ALICE);
        vm.prank(ALICE);
        game.commit(c);

        vm.warp(block.timestamp + (time % 400));

        vm.prank(other);
        try game.reveal("code", salt) {
            revert("other account must not win");
        } catch {}

        bool inWindow = block.timestamp >= game.commitEnd() && block.timestamp < game.revealEnd();
        vm.prank(ALICE);
        try game.reveal("code", salt) {
            assert(inWindow);
        } catch {
            assert(!inWindow);
        }
    }
}

/// Performs random credits and withdrawals for the invariant test.
contract PaymentsHandler is Base {
    SecurePullPayments public payments = new SecurePullPayments();
    address[3] public users = [ALICE, BOB, MALLORY];

    function add(uint256 who, uint96 amount) external {
        if (amount == 0) return;
        vm.deal(address(this), amount);
        payments.addRecipient{value: amount}(users[who % 3]);
    }

    function withdraw(uint256 who) external {
        address user = users[who % 3];
        if (payments.owed(user) == 0) return;
        vm.prank(user);
        payments.withdraw();
    }

    function totalOwed() external view returns (uint256 total) {
        for (uint256 i = 0; i < 3; i++) total += payments.owed(users[i]);
    }
}

contract PaymentsInvariantTest {
    PaymentsHandler handler;

    function setUp() public {
        handler = new PaymentsHandler();
    }

    // Tells Foundry which contract to call randomly.
    function targetContracts() public view returns (address[] memory targets) {
        targets = new address[](1);
        targets[0] = address(handler);
    }

    function invariant_balanceMatchesCredits() public view {
        assert(address(handler.payments()).balance == handler.totalOwed());
    }
}
