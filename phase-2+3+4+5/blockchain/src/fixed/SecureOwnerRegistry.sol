// SPDX-License-Identifier: MIT
pragma solidity 0.8.28;

import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";
import {Ownable2Step} from "@openzeppelin/contracts/access/Ownable2Step.sol";

/// @title SecureOwnerRegistry
/// @notice Version corrigée de TxOriginWallet (laboratoire EtherShield).
/// @dev Règle préservée : seul l'owner, en tant qu'appelant DIRECT, déplace les
///      fonds. `onlyOwner` compare `msg.sender` à l'owner ; un contrat
///      intermédiaire est donc refusé même si l'owner a signé la transaction.
contract SecureOwnerRegistry is Ownable2Step {
    event FundsTransferred(address indexed caller, address indexed to, uint256 amount);

    error TransferFailed();

    constructor(address initialOwner) payable Ownable(initialOwner) {}

    receive() external payable {}

    /// @notice Déplace des fonds ; réservé à l'owner en appel direct.
    function transferFunds(address payable to, uint256 amount) external onlyOwner {
        emit FundsTransferred(msg.sender, to, amount);
        (bool success,) = to.call{value: amount}("");
        if (!success) revert TransferFailed();
    }
}
