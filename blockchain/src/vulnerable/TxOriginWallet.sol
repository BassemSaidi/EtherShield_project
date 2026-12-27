// SPDX-License-Identifier: MIT
pragma solidity 0.8.28;

/// @title TxOriginWallet
/// @notice VOLONTAIREMENT VULNÉRABLE. Laboratoire EtherShield, Anvil local uniquement.
/// @dev Propriété attendue : seul l'owner, en appelant lui-même le wallet, déplace les fonds.
///      Propriété violée : `tx.origin` désigne l'utilisateur qui a signé la transaction,
///      même quand l'appel est fait par un contrat intermédiaire.
contract TxOriginWallet {
    address public immutable owner;

    event FundsTransferred(address indexed caller, address indexed to, uint256 amount);

    error NotOwner(address origin);
    error TransferFailed();

    constructor() payable {
        owner = msg.sender;
    }

    receive() external payable {}

    /// @dev VULNÉRABILITÉ : l'appelant direct (msg.sender) n'est jamais vérifié.
    function transferFunds(address payable to, uint256 amount) external {
        if (tx.origin != owner) revert NotOwner(tx.origin);
        emit FundsTransferred(msg.sender, to, amount);
        (bool success,) = to.call{value: amount}("");
        if (!success) revert TransferFailed();
    }
}
