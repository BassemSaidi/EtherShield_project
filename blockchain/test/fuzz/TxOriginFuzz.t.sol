// SPDX-License-Identifier: MIT
pragma solidity 0.8.28;

import {Test} from "forge-std/Test.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";
import {SecureOwnerRegistry} from "../../src/fixed/SecureOwnerRegistry.sol";
import {TxOriginIntermediary} from "../helpers/TxOriginIntermediary.sol";

contract TxOriginFuzzTest is Test {
    address payable internal recipient = payable(makeAddr("recipient"));

    function _wallet(address owner, uint256 funds) internal returns (SecureOwnerRegistry wallet) {
        wallet = new SecureOwnerRegistry(owner);
        vm.deal(address(wallet), funds);
    }

    /// @dev Appel direct, tx.origin quelconque : seul msg.sender compte.
    function testFuzz_NonOwnerRejectedWhateverTheOrigin(address owner, address caller, address origin, uint96 funds)
        public
    {
        vm.assume(owner != address(0) && caller != owner);
        SecureOwnerRegistry wallet = _wallet(owner, funds);
        vm.expectRevert(abi.encodeWithSelector(Ownable.OwnableUnauthorizedAccount.selector, caller));
        vm.prank(caller, origin);
        wallet.transferFunds(recipient, funds);
        assertEq(address(wallet).balance, funds);
        assertEq(recipient.balance, 0);
    }

    /// @dev L'intermédiaire n'obtient aucun privilège, quel que soit l'owner.
    function testFuzz_IntermediaryNeverGainsPrivilege(address owner, uint96 funds) public {
        vm.assume(owner != address(0));
        SecureOwnerRegistry wallet = _wallet(owner, funds);
        TxOriginIntermediary intermediary = new TxOriginIntermediary(address(wallet), recipient);
        vm.assume(owner != address(intermediary));
        vm.expectRevert(abi.encodeWithSelector(Ownable.OwnableUnauthorizedAccount.selector, address(intermediary)));
        vm.prank(owner, owner);
        intermediary.claimReward();
        assertEq(address(wallet).balance, funds);
    }

    function testFuzz_OwnerTransfersAnyAvailableAmount(address owner, uint96 funds, uint256 amount) public {
        vm.assume(owner != address(0));
        SecureOwnerRegistry wallet = _wallet(owner, funds);
        amount = bound(amount, 0, funds);
        vm.prank(owner, owner);
        wallet.transferFunds(recipient, amount);
        assertEq(recipient.balance, amount);
        assertEq(address(wallet).balance, funds - amount);
    }
}
