// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {Route} from "../libraries/RouteLib.sol";

interface IRouter {
    function swap(
        Route[] calldata routes,
        address recipient,
        uint256 amountIn,
        uint256 amountOutMin,
        uint256 deadline
    ) external payable returns (uint256 amountOut);

    function feeCollector() external view returns (address);
    function feeRate() external view returns (uint256);
    function feeDenominator() external view returns (uint256);
}
