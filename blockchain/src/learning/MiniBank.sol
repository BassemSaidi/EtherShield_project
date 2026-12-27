// SPDX-License-Identifier: MIT
pragma solidity 0.8.28;

/// @notice Mini-contrat d'apprentissage : payable, msg.sender, msg.value, call, etat.
contract MiniBank {
    mapping(address => uint256) public balances;

    function deposit() external payable {
        require(msg.value > 0, "montant nul");
        balances[msg.sender] += msg.value;
    }

    function withdraw(uint256 amount) external {
        require(balances[msg.sender] >= amount, "solde insuffisant"); // Check
        balances[msg.sender] -= amount;                               // Effect
        (bool ok,) = msg.sender.call{value: amount}("");              // Interaction
        require(ok, "transfert refuse");
    }
}
