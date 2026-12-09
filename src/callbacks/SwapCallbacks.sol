// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

/// @dev Pool callback stubs. Router can inherit or compose these later.
abstract contract SwapCallbacks {
    function uniswapV3SwapCallback(int256, int256, bytes calldata) external virtual {
        revert("TODO: uniswapV3SwapCallback");
    }

    function pancakeV3SwapCallback(int256, int256, bytes calldata) external virtual {
        revert("TODO: pancakeV3SwapCallback");
    }

    function unlockCallback(bytes calldata) external virtual returns (bytes memory) {
        revert("TODO: unlockCallback");
    }
}
