// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {IAdapter} from "./IAdapter.sol";
import {Route} from "../libraries/RouteLib.sol";

/// @dev Pancake/Uniswap V3 style adapter stub.
contract V3Adapter is IAdapter {
    function swapHop(Route calldata, uint256) external payable returns (uint256) {
        revert("TODO: V3Adapter");
    }
}
