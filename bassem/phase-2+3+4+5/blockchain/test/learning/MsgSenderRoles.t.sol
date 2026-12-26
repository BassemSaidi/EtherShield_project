// SPDX-License-Identifier: MIT
pragma solidity 0.8.28;

import {Test} from "forge-std/Test.sol";

/// @notice Mini-contrat d'étude (phase 2) : owner, rôle et msg.sender.
contract MiniRoles {
    address public immutable owner;
    mapping(address account => bool allowed) public isEditor;
    uint256 public value;

    error NotOwner(address caller);
    error NotEditor(address caller);

    constructor() {
        owner = msg.sender;
    }

    function setEditor(address account, bool allowed) external {
        if (msg.sender != owner) revert NotOwner(msg.sender);
        isEditor[account] = allowed;
    }

    function setValue(uint256 newValue) external {
        if (!isEditor[msg.sender]) revert NotEditor(msg.sender);
        value = newValue;
    }
}

/// @notice Relais : le contrat cible voit l'adresse du relais comme msg.sender.
contract MiniRelay {
    function forward(MiniRoles target, uint256 newValue) external {
        target.setValue(newValue);
    }
}

contract MsgSenderRolesTest is Test {
    MiniRoles internal roles;
    address internal editor = makeAddr("editor");
    address internal stranger = makeAddr("stranger");

    function setUp() public {
        roles = new MiniRoles();
        roles.setEditor(editor, true);
    }

    function test_DeployerIsOwner() public view {
        assertEq(roles.owner(), address(this));
    }

    function test_EditorCanSetValue() public {
        vm.prank(editor);
        roles.setValue(42);
        assertEq(roles.value(), 42);
    }

    function test_StrangerIsRejected() public {
        vm.expectRevert(abi.encodeWithSelector(MiniRoles.NotEditor.selector, stranger));
        vm.prank(stranger);
        roles.setValue(42);
        assertEq(roles.value(), 0);
    }

    /// @dev Moindre privilège : être owner ne donne pas le rôle editor.
    function test_OwnerIsNotImplicitlyEditor() public {
        vm.expectRevert(abi.encodeWithSelector(MiniRoles.NotEditor.selector, address(this)));
        roles.setValue(42);
    }

    /// @dev msg.sender est l'appelant DIRECT : ici le relais, pas l'editor.
    function test_MsgSenderIsTheDirectCaller() public {
        MiniRelay relay = new MiniRelay();
        vm.expectRevert(abi.encodeWithSelector(MiniRoles.NotEditor.selector, address(relay)));
        vm.prank(editor);
        relay.forward(roles, 42);
    }
}
