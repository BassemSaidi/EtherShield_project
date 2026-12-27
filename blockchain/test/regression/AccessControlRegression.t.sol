// SPDX-License-Identifier: MIT
pragma solidity 0.8.28;

import {Test} from "forge-std/Test.sol";
import {IAccessControl} from "@openzeppelin/contracts/access/IAccessControl.sol";
import {SecureRoleRegistry} from "../../src/fixed/SecureRoleRegistry.sol";

contract AccessControlRegressionTest is Test {
    uint256 internal constant INITIAL_VALUE = 100;
    uint256 internal constant ATTACK_VALUE = 9_999;

    SecureRoleRegistry internal registry;
    bytes32 internal editorRole;
    bytes32 internal adminRole;
    address internal admin = makeAddr("admin");
    address internal editor = makeAddr("editor");
    address internal attacker = makeAddr("attacker");

    function setUp() public {
        registry = new SecureRoleRegistry(admin, INITIAL_VALUE);
        editorRole = registry.EDITOR_ROLE();
        adminRole = registry.DEFAULT_ADMIN_ROLE();
        vm.prank(admin);
        registry.grantRole(editorRole, editor);
    }

    function _expectUnauthorized(address account, bytes32 role) internal {
        vm.expectRevert(abi.encodeWithSelector(IAccessControl.AccessControlUnauthorizedAccount.selector, account, role));
    }

    /// @dev Même scénario que testExploit_UnauthorizedAccountChangesSetting.
    function testRegression_UnauthorizedAccountRejected() public {
        _expectUnauthorized(attacker, editorRole);
        vm.prank(attacker);
        registry.setCriticalParameter(ATTACK_VALUE);
        assertEq(registry.criticalParameter(), INITIAL_VALUE);
    }

    /// @dev Même scénario que testExploit_RevokedEditorStillChangesSetting.
    function testRegression_RevokedRoleCannotEdit() public {
        vm.prank(admin);
        registry.revokeRole(editorRole, editor);
        assertFalse(registry.hasRole(editorRole, editor));

        _expectUnauthorized(editor, editorRole);
        vm.prank(editor);
        registry.setCriticalParameter(ATTACK_VALUE);
        assertEq(registry.criticalParameter(), INITIAL_VALUE);
    }

    function testRegression_EditorCanEdit() public {
        vm.expectEmit(address(registry));
        emit SecureRoleRegistry.CriticalParameterUpdated(editor, INITIAL_VALUE, 150);
        vm.prank(editor);
        registry.setCriticalParameter(150);
        assertEq(registry.criticalParameter(), 150);
    }

    function testRegression_AttackerCannotGrantItselfRole() public {
        _expectUnauthorized(attacker, adminRole);
        vm.prank(attacker);
        registry.grantRole(editorRole, attacker);
        assertFalse(registry.hasRole(editorRole, attacker));
    }

    /// @dev Un editor ne peut pas nommer d'autres editors.
    function testRegression_EditorCannotGrantRole() public {
        _expectUnauthorized(editor, adminRole);
        vm.prank(editor);
        registry.grantRole(editorRole, attacker);
        assertFalse(registry.hasRole(editorRole, attacker));
    }

    /// @dev Moindre privilège : l'admin n'est pas editor par défaut.
    function testRegression_AdminIsNotEditorByDefault() public {
        _expectUnauthorized(admin, editorRole);
        vm.prank(admin);
        registry.setCriticalParameter(ATTACK_VALUE);
        assertEq(registry.criticalParameter(), INITIAL_VALUE);
    }

    function testRegression_ZeroAdminRejected() public {
        vm.expectRevert(SecureRoleRegistry.ZeroAdmin.selector);
        new SecureRoleRegistry(address(0), INITIAL_VALUE);
    }
}
