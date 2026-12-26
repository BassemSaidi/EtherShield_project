// SPDX-License-Identifier: MIT
pragma solidity 0.8.28;

/// @notice VOLONTAIREMENT VULNERABLE. Laboratoire local uniquement.
contract ReentrancyVault {
    mapping(address => uint256) public credits;

    error NothingToWithdraw();
    error TransferFailed();

    function deposit() external payable {
        credits[msg.sender] += msg.value;
    }

    function withdraw() external {
        uint256 amount = credits[msg.sender];
        if (amount == 0) revert NothingToWithdraw();

        // FAILLE : appel externe AVANT la mise a jour du credit.
        (bool ok,) = msg.sender.call{value: amount}("");
        if (!ok) revert TransferFailed();

        credits[msg.sender] = 0;
    }
}
