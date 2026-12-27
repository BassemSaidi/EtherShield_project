// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {ECDSA} from "@openzeppelin/contracts/utils/cryptography/ECDSA.sol";
import {EIP712} from "@openzeppelin/contracts/utils/cryptography/EIP712.sol";

/// @title SecureSignedRegistry
/// @notice Version corrigee de ReplayRegistry : une signature = une seule utilisation.
contract SecureSignedRegistry is EIP712 {
    bytes32 public constant CLAIM_TYPEHASH =
        keccak256("Claim(address account,uint256 amount,uint256 nonce,uint256 deadline)");

    address public immutable signer;
    mapping(address => uint256) public points;
    mapping(address => uint256) public nonces;

    event PointsAwarded(address indexed account, uint256 amount, uint256 nonce);

    constructor(address signer_) EIP712("EtherShield", "1") {
        require(signer_ != address(0), "Signataire invalide");
        signer = signer_;
    }

    /// @notice Message a signer, lie a ce contrat et a cette blockchain (EIP-712).
    function getDigest(address account, uint256 amount, uint256 nonce, uint256 deadline)
        public
        view
        returns (bytes32)
    {
        return _hashTypedDataV4(keccak256(abi.encode(CLAIM_TYPEHASH, account, amount, nonce, deadline)));
    }

    /// @notice Donne des points une seule fois par signature.
    function claimPoints(address account, uint256 amount, uint256 nonce, uint256 deadline, bytes calldata signature)
        external
    {
        // 1. La signature ne doit pas etre expiree.
        require(block.timestamp <= deadline, "Signature expiree");

        // 2. Le nonce doit etre celui attendu.
        require(nonce == nonces[account], "Nonce invalide");

        // 3. La signature doit venir du signataire.
        address recovered = ECDSA.recover(getDigest(account, amount, nonce, deadline), signature);
        require(recovered == signer, "Signature invalide");

        // 4. CORRECTION : le nonce est consomme, la signature ne peut plus servir.
        nonces[account] = nonce + 1;

        points[account] += amount;
        emit PointsAwarded(account, amount, nonce);
    }
}