// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {ECDSA} from "@openzeppelin/contracts/utils/cryptography/ECDSA.sol";
import {MessageHashUtils} from "@openzeppelin/contracts/utils/cryptography/MessageHashUtils.sol";

/// @title ReplayRegistry
/// @notice VOLONTAIREMENT VULNERABLE : laboratoire local uniquement.
contract ReplayRegistry {
    address public immutable signer;
    mapping(address => uint256) public points;

    event PointsAwarded(address indexed account, uint256 amount);

    constructor(address signer_) {
        require(signer_ != address(0), "Signataire invalide");
        signer = signer_;
    }

    /// @notice Calcule le message que le signataire doit signer.
    function getDigest(address account, uint256 amount) public pure returns (bytes32) {
        bytes32 messageHash = keccak256(abi.encode(account, amount));
        return MessageHashUtils.toEthSignedMessageHash(messageHash);
    }

    /// @notice Donne des points si la signature vient du signataire.
    function claimPoints(address account, uint256 amount, bytes calldata signature) external {
        address recovered = ECDSA.recover(getDigest(account, amount), signature);
        require(recovered == signer, "Signature invalide");

        // FAILLE : rien ne marque la signature comme deja utilisee.
        // Il manque un nonce, une deadline et un domaine EIP-712.
        points[account] += amount;
        emit PointsAwarded(account, amount);
    }
}