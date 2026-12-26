// SPDX-License-Identifier: MIT
pragma solidity 0.8.28;

/// @title AccessControlRegistry
/// @notice VOLONTAIREMENT VULNÉRABLE. Laboratoire EtherShield, Anvil local uniquement.
/// @dev Propriété attendue : seul un editor nommé par l'admin modifie `criticalParameter`.
///      Propriété violée : `setCriticalParameter` ne vérifie jamais `isEditor[msg.sender]`.
contract AccessControlRegistry {
    address public immutable admin;
    mapping(address account => bool allowed) public isEditor;
    uint256 public criticalParameter;

    event EditorUpdated(address indexed account, bool allowed);
    event CriticalParameterUpdated(address indexed caller, uint256 oldValue, uint256 newValue);

    error NotAdmin(address caller);

    constructor(uint256 initialValue) {
        admin = msg.sender;
        criticalParameter = initialValue;
    }

    /// @notice Gestion des editors : cette fonction est correctement protégée.
    function setEditor(address account, bool allowed) external {
        if (msg.sender != admin) revert NotAdmin(msg.sender);
        isEditor[account] = allowed;
        emit EditorUpdated(account, allowed);
    }

    /// @notice Réservée aux editors selon la spécification.
    /// @dev VULNÉRABILITÉ : contrôle d'autorisation absent, tout compte peut appeler.
    function setCriticalParameter(uint256 newValue) external {
        uint256 oldValue = criticalParameter;
        criticalParameter = newValue;
        emit CriticalParameterUpdated(msg.sender, oldValue, newValue);
    }
}
