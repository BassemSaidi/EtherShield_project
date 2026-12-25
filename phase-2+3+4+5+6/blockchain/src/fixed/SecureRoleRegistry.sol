// SPDX-License-Identifier: MIT
pragma solidity 0.8.28;

import {AccessControl} from "@openzeppelin/contracts/access/AccessControl.sol";

/// @title SecureRoleRegistry
/// @notice Version corrigée de AccessControlRegistry (laboratoire EtherShield).
/// @dev Règle préservée : seul un compte possédant EDITOR_ROLE au moment de
///      l'appel modifie `criticalParameter`. L'admin gère les rôles mais ne
///      reçoit pas EDITOR_ROLE automatiquement (moindre privilège).
contract SecureRoleRegistry is AccessControl {
    bytes32 public constant EDITOR_ROLE = keccak256("EDITOR_ROLE");

    uint256 public criticalParameter;

    event CriticalParameterUpdated(address indexed caller, uint256 oldValue, uint256 newValue);

    error ZeroAdmin();

    constructor(address initialAdmin, uint256 initialValue) {
        if (initialAdmin == address(0)) revert ZeroAdmin();
        _grantRole(DEFAULT_ADMIN_ROLE, initialAdmin);
        criticalParameter = initialValue;
    }

    /// @notice Modifie le paramètre ; réservé à EDITOR_ROLE.
    function setCriticalParameter(uint256 newValue) external onlyRole(EDITOR_ROLE) {
        uint256 oldValue = criticalParameter;
        criticalParameter = newValue;
        emit CriticalParameterUpdated(msg.sender, oldValue, newValue);
    }
}
