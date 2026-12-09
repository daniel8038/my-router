// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {Route} from "../libraries/RouteLib.sol";

interface IAdapter {
    /// @dev Execute a single hop. Empty for now.
    function swapHop(Route calldata route, uint256 amountIn) external payable returns (uint256 amountOut);
}
