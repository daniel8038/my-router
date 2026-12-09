// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {Initializable} from "@openzeppelin/contracts-upgradeable/proxy/utils/Initializable.sol";
import {OwnableUpgradeable} from "@openzeppelin/contracts-upgradeable/access/OwnableUpgradeable.sol";
import {PausableUpgradeable} from "@openzeppelin/contracts-upgradeable/utils/PausableUpgradeable.sol";
import {ReentrancyGuard} from "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

import {IRouter} from "./interfaces/IRouter.sol";
import {Route, RouteKind} from "./libraries/RouteLib.sol";
import {SwapCallbacks} from "./callbacks/SwapCallbacks.sol";

/// @title Aggregator Router (upgradeable scaffold, no swap logic yet).
/// @dev Deploy behind TransparentUpgradeableProxy. Do not use implementation directly.
contract Router is
    Initializable,
    OwnableUpgradeable,
    PausableUpgradeable,
    ReentrancyGuard,
    IRouter,
    SwapCallbacks
{
    address public override feeCollector;
    uint256 public override feeRate;
    uint256 public override feeDenominator;

    error NotImplemented();
    error InvalidFeeCollector();
    error InvalidFeeDenominator();

    /// @custom:oz-upgrades-unsafe-allow constructor
    constructor() {
        _disableInitializers();
    }

    function initialize(address owner_, address feeCollector_, uint256 feeRate_, uint256 feeDenominator_)
        external
        initializer
    {
        if (feeCollector_ == address(0)) revert InvalidFeeCollector();
        if (feeDenominator_ == 0) revert InvalidFeeDenominator();

        __Ownable_init(owner_);
        __Pausable_init();

        feeCollector = feeCollector_;
        feeRate = feeRate_;
        feeDenominator = feeDenominator_;
    }

    function setFeeCollector(address feeCollector_) external onlyOwner {
        if (feeCollector_ == address(0)) revert InvalidFeeCollector();
        feeCollector = feeCollector_;
    }

    function setFeeRate(uint256 feeRate_) external onlyOwner {
        feeRate = feeRate_;
    }

    function pause() external onlyOwner {
        _pause();
    }

    function unpause() external onlyOwner {
        _unpause();
    }

    /// @inheritdoc IRouter
    function swap(
        Route[] calldata routes,
        address recipient,
        uint256 amountIn,
        uint256 amountOutMin,
        uint256 deadline
    ) external payable override whenNotPaused nonReentrant returns (uint256 amountOut) {
        routes;
        recipient;
        amountIn;
        amountOutMin;
        deadline;
        revert NotImplemented();
    }

    /// @dev Placeholder dispatch by kind. Wire adapters later.
    function _dispatch(Route calldata route, uint256 amountIn) internal pure returns (uint256) {
        if (route.kind == RouteKind.V2) revert NotImplemented();
        if (route.kind == RouteKind.V3) revert NotImplemented();
        if (route.kind == RouteKind.V4) revert NotImplemented();
        if (route.kind == RouteKind.Flap) revert NotImplemented();
        amountIn;
        revert NotImplemented();
    }

    receive() external payable {}

    /// @dev Reserved storage for future upgrades.
    uint256[50] private __gap;
}
