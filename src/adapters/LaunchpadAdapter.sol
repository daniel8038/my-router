// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {IAdapter} from "./IAdapter.sol";
import {Route} from "../libraries/RouteLib.sol";

/// @dev Launchpad / bonding-curve adapter stub (e.g. Flap).
contract LaunchpadAdapter is IAdapter {
    function swapHop(Route calldata, uint256) external payable returns (uint256) {
        revert("TODO: LaunchpadAdapter");
    }
}
