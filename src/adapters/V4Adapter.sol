// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {IAdapter} from "./IAdapter.sol";
import {Route} from "../libraries/RouteLib.sol";

/// @dev Uniswap V4 style adapter stub.
contract V4Adapter is IAdapter {
    function swapHop(Route calldata, uint256) external payable returns (uint256) {
        revert("TODO: V4Adapter");
    }
}
