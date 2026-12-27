// SPDX-License-Identifier: MIT
pragma solidity 0.8.28;

/// The few Foundry cheatcodes we use (avoids installing forge-std).
interface Vm {
    function prank(address sender) external;
    function deal(address account, uint256 balance) external;
    function warp(uint256 timestamp) external;
}

abstract contract Base {
    Vm internal constant vm = Vm(0x7109709ECfa91a80626fF3989D68f67F5b1DD12D);
    address internal constant ALICE = address(0xA11CE);
    address internal constant BOB = address(0xB0B);
    address internal constant MALLORY = address(0xBAD);
}

/// Test recipient that refuses every payment.
contract RejectingReceiver {
    receive() external payable {
        revert("I refuse");
    }
}
