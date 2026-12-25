// SPDX-License-Identifier: MIT
pragma solidity 0.8.28;

/// @notice INTENTIONALLY VULNERABLE - local lab only.
/// The owner registers payments, then pays everyone in one loop.
contract DenialOfServicePayout {
    address public immutable owner;
    address[] public recipients;
    mapping(address => uint256) public owed;

    constructor() {
        owner = msg.sender;
    }

    function addRecipient(address recipient) external payable {
        require(msg.sender == owner, "not owner");
        require(msg.value > 0, "no value");
        if (owed[recipient] == 0) recipients.push(recipient);
        owed[recipient] += msg.value;
    }

    // Vulnerability: one failing transfer reverts the whole batch.
    function payAll() external {
        for (uint256 i = 0; i < recipients.length; i++) {
            address recipient = recipients[i];
            uint256 amount = owed[recipient];
            if (amount == 0) continue;
            owed[recipient] = 0;
            (bool ok, ) = recipient.call{value: amount}("");
            require(ok, "payment failed");
        }
    }
}
