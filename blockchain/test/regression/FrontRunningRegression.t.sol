// SPDX-License-Identifier: MIT
pragma solidity 0.8.28;

import {Base} from "../Vm.sol";
import {SecureCommitReveal} from "../../src/fixed/SecureCommitReveal.sol";

contract FrontRunningRegressionTest is Base {
    SecureCommitReveal game;
    bytes32 constant SALT = keccak256("alice-salt");

    function setUp() public {
        game = new SecureCommitReveal(keccak256("open-sesame"), 1 hours, 1 hours);
    }

    function _aliceCommits() internal {
        bytes32 c = game.makeCommitment("open-sesame", SALT, ALICE);
        vm.prank(ALICE);
        game.commit(c);
    }

    function _expectRevealFails(address who, string memory code, bytes32 salt) internal {
        vm.prank(who);
        try game.reveal(code, salt) {
            revert("reveal should fail");
        } catch {}
    }

    function test_copiedRevealFails_aliceWins() public {
        _aliceCommits();
        vm.warp(game.commitEnd());
        _expectRevealFails(MALLORY, "open-sesame", SALT);
        vm.prank(ALICE);
        game.reveal("open-sesame", SALT);
        assert(game.winner() == ALICE);
    }

    function test_copiedCommitmentIsUseless() public {
        bytes32 c = game.makeCommitment("open-sesame", SALT, ALICE);
        vm.prank(MALLORY);
        game.commit(c);
        _aliceCommits();
        vm.warp(game.commitEnd());
        _expectRevealFails(MALLORY, "open-sesame", SALT);
    }

    function test_revealOutsideWindowFails() public {
        _aliceCommits();
        _expectRevealFails(ALICE, "open-sesame", SALT);
        vm.warp(game.revealEnd());
        _expectRevealFails(ALICE, "open-sesame", SALT);
    }

    function test_wrongSaltFails() public {
        _aliceCommits();
        vm.warp(game.commitEnd());
        _expectRevealFails(ALICE, "open-sesame", keccak256("other"));
    }

    function test_lateCommitFails() public {
        vm.warp(game.commitEnd());
        vm.prank(MALLORY);
        try game.commit(bytes32(uint256(1))) {
            revert("commit should fail");
        } catch {}
    }
}
