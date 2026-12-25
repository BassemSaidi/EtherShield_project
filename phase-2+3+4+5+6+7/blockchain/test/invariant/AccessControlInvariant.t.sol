// SPDX-License-Identifier: MIT
pragma solidity 0.8.28;

import {Test} from "forge-std/Test.sol";
import {SecureRoleRegistry} from "../../src/fixed/SecureRoleRegistry.sol";

/// @dev Exécute des séquences aléatoires et tient un modèle de référence
///      indépendant du contrat (qui est editor, quelle valeur est attendue).
contract AccessControlHandler is Test {
    SecureRoleRegistry public immutable registry;
    address public immutable admin;
    bytes32 internal immutable editorRole;

    address[] internal actors;
    mapping(address account => bool allowed) public modelEditor;
    uint256 public modelValue;
    uint256 public unauthorizedSuccesses;
    uint256 public authorizedFailures;
    uint256 public unauthorizedGrants;

    constructor(SecureRoleRegistry registry_, address admin_) {
        registry = registry_;
        admin = admin_;
        editorRole = registry_.EDITOR_ROLE();
        modelValue = registry_.criticalParameter();
        actors.push(admin_);
        actors.push(makeAddr("actor1"));
        actors.push(makeAddr("actor2"));
        actors.push(makeAddr("actor3"));
        actors.push(makeAddr("actor4"));
    }

    function actorCount() external view returns (uint256) {
        return actors.length;
    }

    function actorAt(uint256 index) external view returns (address) {
        return actors[index];
    }

    function grant(uint256 seed) external {
        address account = _actor(seed);
        vm.prank(admin);
        registry.grantRole(editorRole, account);
        modelEditor[account] = true;
    }

    function revoke(uint256 seed) external {
        address account = _actor(seed);
        vm.prank(admin);
        registry.revokeRole(editorRole, account);
        modelEditor[account] = false;
    }

    /// @dev Tentative d'élévation de privilège par un compte non admin.
    function tryGrantWithoutAdmin(uint256 callerSeed, uint256 targetSeed) external {
        address caller = actors[bound(callerSeed, 1, actors.length - 1)];
        address target = _actor(targetSeed);
        vm.prank(caller);
        try registry.grantRole(editorRole, target) {
            unauthorizedGrants++;
        } catch {}
    }

    function setParameter(uint256 seed, uint256 newValue) external {
        address caller = _actor(seed);
        vm.prank(caller);
        try registry.setCriticalParameter(newValue) {
            if (modelEditor[caller]) modelValue = newValue;
            else unauthorizedSuccesses++;
        } catch {
            if (modelEditor[caller]) authorizedFailures++;
        }
    }

    function _actor(uint256 seed) internal view returns (address) {
        return actors[bound(seed, 0, actors.length - 1)];
    }
}

contract AccessControlInvariantTest is Test {
    SecureRoleRegistry internal registry;
    AccessControlHandler internal handler;

    function setUp() public {
        address admin = makeAddr("admin");
        registry = new SecureRoleRegistry(admin, 100);
        handler = new AccessControlHandler(registry, admin);
        targetContract(address(handler));
    }

    /// @dev Un compte sans rôle ne modifie jamais le paramètre.
    function invariant_OnlyEditorsChangeParameter() public view {
        assertEq(handler.unauthorizedSuccesses(), 0);
        assertEq(registry.criticalParameter(), handler.modelValue());
    }

    /// @dev La correction ne bloque jamais un editor légitime.
    function invariant_EditorsAreNeverBlocked() public view {
        assertEq(handler.authorizedFailures(), 0);
    }

    /// @dev Les rôles changent uniquement par décision de l'admin.
    function invariant_RolesMatchAdminDecisions() public view {
        assertEq(handler.unauthorizedGrants(), 0);
        bytes32 role = registry.EDITOR_ROLE();
        for (uint256 i = 0; i < handler.actorCount(); i++) {
            address account = handler.actorAt(i);
            assertEq(registry.hasRole(role, account), handler.modelEditor(account));
        }
    }
}
