// SPDX-License-Identifier: MIT
pragma solidity 0.8.28;

/// @notice Fixed version of FrontRunningSale (commit, then reveal).
contract SecureCommitReveal {
    bytes32 public immutable codeHash;
    uint256 public immutable commitEnd;
    uint256 public immutable revealEnd;
    address public winner;
    mapping(address => bytes32) public commitments;

    constructor(bytes32 _codeHash, uint256 commitDuration, uint256 revealDuration) {
        codeHash = _codeHash;
        commitEnd = block.timestamp + commitDuration;
        revealEnd = commitEnd + revealDuration;
    }

    /// Binds the answer to the account, this contract and this chain.
    function makeCommitment(string calldata code, bytes32 salt, address player)
        public view returns (bytes32)
    {
        return keccak256(abi.encode(code, salt, player, address(this), block.chainid));
    }

    function commit(bytes32 commitment) external {
        require(block.timestamp < commitEnd, "commit closed");
        commitments[msg.sender] = commitment;
    }

    function reveal(string calldata code, bytes32 salt) external {
        require(block.timestamp >= commitEnd && block.timestamp < revealEnd, "not reveal phase");
        require(winner == address(0), "already claimed");
        require(commitments[msg.sender] == makeCommitment(code, salt, msg.sender), "bad commitment");
        require(keccak256(bytes(code)) == codeHash, "wrong code");
        winner = msg.sender;
    }
}
