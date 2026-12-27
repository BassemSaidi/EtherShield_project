// SPDX-License-Identifier: MIT
pragma solidity 0.8.28;

/// @notice INTENTIONALLY VULNERABLE - local lab only.
/// One ticket goes to the first account that submits the right code.
contract FrontRunningSale {
    bytes32 public immutable codeHash;
    address public winner;

    constructor(bytes32 _codeHash) {
        codeHash = _codeHash;
    }

    // Vulnerability: the code is readable in the pending transaction,
    // and only the order of execution decides who wins.
    function claim(string calldata code) external {
        require(winner == address(0), "already claimed");
        require(keccak256(bytes(code)) == codeHash, "wrong code");
        winner = msg.sender;
    }
}
