// SPDX-License-Identifier: MIT
pragma solidity 0.8.28;

import {Test} from "forge-std/Test.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";
import {SecureOwnerRegistry} from "../../src/fixed/SecureOwnerRegistry.sol";
import {TxOriginIntermediary} from "../helpers/TxOriginIntermediary.sol";

contract TxOriginRegressionTest is Test {
    uint256 internal constant FUNDS = 10 ether;

    SecureOwnerRegistry internal wallet;
    TxOriginIntermediary internal intermediary;
    address internal owner = makeAddr("owner");
    address internal newOwner = makeAddr("newOwner");
    address payable internal attacker = payable(makeAddr("attacker"));

    function setUp() public {
        vm.deal(owner, FUNDS);
        vm.prank(owner, owner);
        wallet = new SecureOwnerRegistry{value: FUNDS}(owner);
        vm.prank(attacker, attacker);
        intermediary = new TxOriginIntermediary(address(wallet), attacker);
    }

    function _expectUnauthorized(address caller) internal {
        vm.expectRevert(abi.encodeWithSelector(Ownable.OwnableUnauthorizedAccount.selector, caller));
    }

    /// @dev Même scénario que testExploit_TxOrigin_IntermediateContractBypassesIntendedCallerCheck.
    function testRegression_OnlyDirectAuthorizedCallerCanExecute() public {
        _expectUnauthorized(address(intermediary));
        vm.prank(owner, owner);
        intermediary.claimReward();
        assertEq(address(wallet).balance, FUNDS);
        assertEq(attacker.balance, 0);

        // Le même owner, en appel direct, est accepté.
        address payable friend = payable(makeAddr("friend"));
        vm.prank(owner, owner);
        wallet.transferFunds(friend, 1 ether);
        assertEq(friend.balance, 1 ether);
    }

    function testRegression_OwnerDirectCallStillWorks() public {
        address payable friend = payable(makeAddr("friend"));
        vm.expectEmit(address(wallet));
        emit SecureOwnerRegistry.FundsTransferred(owner, friend, 1 ether);
        vm.prank(owner, owner);
        wallet.transferFunds(friend, 1 ether);
        assertEq(friend.balance, 1 ether);
        assertEq(address(wallet).balance, FUNDS - 1 ether);
    }

    function testRegression_AttackerDirectCallRejected() public {
        _expectUnauthorized(attacker);
        vm.prank(attacker, attacker);
        wallet.transferFunds(attacker, FUNDS);
        assertEq(address(wallet).balance, FUNDS);
    }

    /// @dev Le nouveau propriétaire doit accepter : une erreur d'adresse est récupérable.
    function testRegression_OwnershipTransferNeedsAcceptance() public {
        vm.prank(owner, owner);
        wallet.transferOwnership(newOwner);
        assertEq(wallet.owner(), owner);

        _expectUnauthorized(newOwner);
        vm.prank(newOwner, newOwner);
        wallet.transferFunds(payable(newOwner), 1 ether);

        vm.prank(newOwner, newOwner);
        wallet.acceptOwnership();
        assertEq(wallet.owner(), newOwner);

        _expectUnauthorized(owner);
        vm.prank(owner, owner);
        wallet.transferFunds(payable(owner), 1 ether);
        assertEq(address(wallet).balance, FUNDS);
    }

    function testRegression_AttackerCannotTakeOwnership() public {
        _expectUnauthorized(attacker);
        vm.prank(attacker, attacker);
        wallet.transferOwnership(attacker);

        _expectUnauthorized(attacker);
        vm.prank(attacker, attacker);
        wallet.acceptOwnership();
        assertEq(wallet.owner(), owner);
    }

    function testRegression_ZeroOwnerRejected() public {
        vm.expectRevert(abi.encodeWithSelector(Ownable.OwnableInvalidOwner.selector, address(0)));
        new SecureOwnerRegistry(address(0));
    }
}
