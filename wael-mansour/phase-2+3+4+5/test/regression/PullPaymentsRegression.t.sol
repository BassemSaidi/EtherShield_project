// SPDX-License-Identifier: MIT
pragma solidity 0.8.28;

import {Base, RejectingReceiver} from "../Vm.sol";
import {SecurePullPayments} from "../../src/fixed/SecurePullPayments.sol";

contract PullPaymentsRegressionTest is Base {
    SecurePullPayments payments;
    address refuser;

    function setUp() public {
        payments = new SecurePullPayments();
        refuser = address(new RejectingReceiver());
        vm.deal(address(this), 10 ether);
        payments.addRecipient{value: 1 ether}(ALICE);
        payments.addRecipient{value: 1 ether}(refuser);
    }

    function test_refuserDoesNotBlockAlice() public {
        vm.prank(refuser);
        try payments.withdraw() {
            revert("refuser should fail");
        } catch {}

        vm.prank(ALICE);
        payments.withdraw();

        assert(ALICE.balance == 1 ether);
        assert(payments.owed(refuser) == 1 ether);
        assert(address(payments).balance == 1 ether);
    }

    function test_cannotWithdrawTwice() public {
        vm.prank(ALICE);
        payments.withdraw();
        vm.prank(ALICE);
        try payments.withdraw() {
            revert("second withdraw should fail");
        } catch {}
    }

    function test_onlyOwnerCanAdd() public {
        vm.deal(MALLORY, 1 ether);
        vm.prank(MALLORY);
        try payments.addRecipient{value: 1 ether}(MALLORY) {
            revert("should fail");
        } catch {}
    }
}
