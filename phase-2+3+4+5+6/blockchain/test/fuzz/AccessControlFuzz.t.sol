// SPDX-License-Identifier: MIT
pragma solidity 0.8.28;

import {Test} from "forge-std/Test.sol";
import {IAccessControl} from "@openzeppelin/contracts/access/IAccessControl.sol";
import {SecureRoleRegistry} from "../../src/fixed/SecureRoleRegistry.sol";

contract AccessControlFuzzTest is Test {
    uint256 internal constant INITIAL_VALUE = 100;

    SecureRoleRegistry internal registry;
    bytes32 internal editorRole;
    address internal admin = makeAddr("admin");

    function setUp() public {
        registry = new SecureRoleRegistry(admin, INITIAL_VALUE);
        editorRole = registry.EDITOR_ROLE();
    }

    function _expectNotEditor(address account) internal {
        vm.expectRevert(
            abi.encodeWithSelector(IAccessControl.AccessControlUnauthorizedAccount.selector, account, editorRole)
        );
    }

    function testFuzz_AccountWithoutRoleCannotEdit(address caller, uint256 newValue) public {
        _expectNotEditor(caller);
        vm.prank(caller);
        registry.setCriticalParameter(newValue);
        assertEq(registry.criticalParameter(), INITIAL_VALUE);
    }

    function testFuzz_GrantThenRevoke(address account, uint256 allowedValue, uint256 deniedValue) public {
        vm.prank(admin);
        registry.grantRole(editorRole, account);
        vm.prank(account);
        registry.setCriticalParameter(allowedValue);
        assertEq(registry.criticalParameter(), allowedValue);

        vm.prank(admin);
        registry.revokeRole(editorRole, account);
        _expectNotEditor(account);
        vm.prank(account);
        registry.setCriticalParameter(deniedValue);
        assertEq(registry.criticalParameter(), allowedValue);
    }

    /// @dev Chaque bit de `grants` décide d'un grant ou d'un revoke : après
    ///      chaque étape, l'accès doit suivre exactement la dernière décision.
    function testFuzz_GrantRevokeSequence(address account, uint8 grants) public {
        for (uint256 i = 0; i < 8; i++) {
            bool granted = (grants >> i) & 1 == 1;
            uint256 previous = registry.criticalParameter();
            uint256 candidate = 1_000 + i;

            vm.prank(admin);
            if (granted) registry.grantRole(editorRole, account);
            else registry.revokeRole(editorRole, account);

            if (!granted) _expectNotEditor(account);
            vm.prank(account);
            registry.setCriticalParameter(candidate);
            assertEq(registry.criticalParameter(), granted ? candidate : previous);
        }
    }

    function testFuzz_NonAdminCannotGrant(address caller, address target) public {
        vm.assume(caller != admin);
        bytes32 adminRole = registry.DEFAULT_ADMIN_ROLE();
        vm.expectRevert(
            abi.encodeWithSelector(IAccessControl.AccessControlUnauthorizedAccount.selector, caller, adminRole)
        );
        vm.prank(caller);
        registry.grantRole(editorRole, target);
        assertFalse(registry.hasRole(editorRole, target));
    }
}
