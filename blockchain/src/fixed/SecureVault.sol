// SPDX-License-Identifier: MIT
pragma solidity 0.8.28;

/// @notice Version corrigee : Checks-Effects-Interactions + verrou anti-reentrance.
contract SecureVault {
    mapping(address => uint256) public credits;
    bool private locked;

    error NothingToWithdraw();
    error TransferFailed();
    error ReentrantCall();

    modifier nonReentrant() {
        if (locked) revert ReentrantCall();
        locked = true;
        _;
        locked = false;
    }

    function deposit() external payable {
        credits[msg.sender] += msg.value;
    }

    function withdraw() external nonReentrant {
        uint256 amount = credits[msg.sender];          // Check
        if (amount == 0) revert NothingToWithdraw();

        credits[msg.sender] = 0;                       // Effect

        (bool ok,) = msg.sender.call{value: amount}(""); // Interaction
        if (!ok) revert TransferFailed();
    }
}
