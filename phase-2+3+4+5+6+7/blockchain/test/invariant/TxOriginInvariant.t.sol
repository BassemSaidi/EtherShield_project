// SPDX-License-Identifier: MIT
pragma solidity 0.8.28;

import {Test} from "forge-std/Test.sol";
import {SecureOwnerRegistry} from "../../src/fixed/SecureOwnerRegistry.sol";
import {TxOriginIntermediary} from "../helpers/TxOriginIntermediary.sol";

/// @dev Séquences aléatoires d'appels directs, indirects et de changements
///      d'owner, comparées à un modèle de référence indépendant du contrat.
contract TxOriginHandler is Test {
    SecureOwnerRegistry public immutable wallet;
    TxOriginIntermediary public immutable intermediary;
    address payable public immutable recipient;

    address[] internal actors;
    address public modelOwner;
    address public modelPending;
    uint256 public modelSent;
    uint256 public unauthorizedSuccesses;
    uint256 public authorizedFailures;

    constructor(SecureOwnerRegistry wallet_, address payable recipient_) {
        wallet = wallet_;
        recipient = recipient_;
        intermediary = new TxOriginIntermediary(address(wallet_), recipient_);
        modelOwner = wallet_.owner();
        actors.push(modelOwner);
        actors.push(makeAddr("actor1"));
        actors.push(makeAddr("actor2"));
    }

    function directCall(uint256 seed, uint256 amount) external {
        address caller = _actor(seed);
        amount = bound(amount, 0, address(wallet).balance / 10);
        vm.prank(caller, caller);
        try wallet.transferFunds(recipient, amount) {
            if (caller == modelOwner) modelSent += amount;
            else unauthorizedSuccesses++;
        } catch {
            if (caller == modelOwner) authorizedFailures++;
        }
    }

    /// @dev L'appelant peut être l'owner : c'est exactement l'attaque tx.origin.
    function indirectCall(uint256 seed) external {
        address caller = _actor(seed);
        vm.prank(caller, caller);
        try intermediary.claimReward() {
            unauthorizedSuccesses++;
        } catch {}
    }

    function proposeOwner(uint256 callerSeed, uint256 targetSeed) external {
        address caller = _actor(callerSeed);
        address target = _actor(targetSeed);
        vm.prank(caller, caller);
        try wallet.transferOwnership(target) {
            if (caller == modelOwner) modelPending = target;
            else unauthorizedSuccesses++;
        } catch {
            if (caller == modelOwner) authorizedFailures++;
        }
    }

    function acceptOwner(uint256 seed) external {
        address caller = _actor(seed);
        vm.prank(caller, caller);
        try wallet.acceptOwnership() {
            if (caller == modelPending) (modelOwner, modelPending) = (caller, address(0));
            else unauthorizedSuccesses++;
        } catch {
            if (caller == modelPending) authorizedFailures++;
        }
    }

    function _actor(uint256 seed) internal view returns (address) {
        return actors[bound(seed, 0, actors.length - 1)];
    }
}

contract TxOriginInvariantTest is Test {
    uint256 internal constant FUNDS = 100 ether;

    SecureOwnerRegistry internal wallet;
    TxOriginHandler internal handler;
    address payable internal recipient = payable(makeAddr("recipient"));

    function setUp() public {
        wallet = new SecureOwnerRegistry{value: FUNDS}(makeAddr("owner"));
        handler = new TxOriginHandler(wallet, recipient);
        targetContract(address(handler));
    }

    /// @dev Aucun appel indirect ou non autorisé n'aboutit jamais.
    function invariant_NoUnauthorizedSuccess() public view {
        assertEq(handler.unauthorizedSuccesses(), 0);
    }

    /// @dev Les fonds ne sortent que par décision directe de l'owner.
    function invariant_FundsMoveOnlyByOwner() public view {
        assertEq(address(wallet).balance, FUNDS - handler.modelSent());
        assertEq(recipient.balance, handler.modelSent());
    }

    /// @dev L'owner légitime n'est jamais bloqué et reste celui du modèle.
    function invariant_OwnerMatchesModel() public view {
        assertEq(handler.authorizedFailures(), 0);
        assertEq(wallet.owner(), handler.modelOwner());
        assertEq(wallet.pendingOwner(), handler.modelPending());
    }
}
