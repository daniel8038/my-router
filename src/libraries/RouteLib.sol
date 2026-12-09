// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

/// @notice Route hop kind. Fill in real dispatch later.
enum RouteKind {
    V2,
    V3,
    V4,
    Flap,
    Unknown
}

/// @notice One hop in an aggregated swap path.
struct Route {
    RouteKind kind;
    address tokenIn;
    address tokenOut;
    address pool;
    uint24 fee;
    int24 tickSpacing;
    address hooks;
    bytes hookData;
    address poolManager;
    bytes32 poolId;
}
