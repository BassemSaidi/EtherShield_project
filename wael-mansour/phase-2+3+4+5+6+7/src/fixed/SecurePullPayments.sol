// SPDX-License-Identifier: MIT
pragma solidity 0.8.28;

/// @notice Fixed version of DenialOfServicePayout (pull payments).
contract SecurePullPayments {
    address public immutable owner;
    mapping(address => uint256) public owed;

    constructor() {
        owner = msg.sender;
    }

    function addRecipient(address recipient) external payable {
        require(msg.sender == owner, "not owner");
        require(msg.value > 0, "no value");
        owed[recipient] += msg.value;
    }

    // Each recipient withdraws alone. State is updated before the call.
    function withdraw() external {
        uint256 amount = owed[msg.sender];
        require(amount > 0, "nothing owed");
        owed[msg.sender] = 0;
        (bool ok, ) = msg.sender.call{value: amount}("");
        require(ok, "payment failed");
    }
}
