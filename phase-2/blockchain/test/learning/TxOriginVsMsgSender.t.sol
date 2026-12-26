// SPDX-License-Identifier: MIT
pragma solidity 0.8.28;

import {Test} from "forge-std/Test.sol";

/// @notice Mini-contrat d'étude (phase 2) : qui la cible voit-elle ?
contract CallerProbe {
    function whoCalls() external view returns (address sender, address origin) {
        return (msg.sender, tx.origin);
    }
}

contract ProbeRelay {
    function relay(CallerProbe probe) external view returns (address sender, address origin) {
        return probe.whoCalls();
    }
}

contract TxOriginVsMsgSenderTest is Test {
    CallerProbe internal probe = new CallerProbe();
    ProbeRelay internal relay = new ProbeRelay();
    address internal user = makeAddr("user");

    function test_DirectCall_SenderEqualsOrigin() public {
        vm.prank(user, user); // fixe msg.sender ET tx.origin
        (address sender, address origin) = probe.whoCalls();
        assertEq(sender, user);
        assertEq(origin, user);
    }

    function test_RelayedCall_SenderIsRelayButOriginIsUser() public {
        vm.prank(user, user);
        (address sender, address origin) = relay.relay(probe);
        assertEq(sender, address(relay));
        assertEq(origin, user);
    }
}
