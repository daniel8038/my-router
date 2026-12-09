// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {Test} from "forge-std/Test.sol";
import {TransparentUpgradeableProxy} from "@openzeppelin/contracts/proxy/transparent/TransparentUpgradeableProxy.sol";
import {Router} from "../src/Router.sol";
import {Route, RouteKind} from "../src/libraries/RouteLib.sol";

contract RouterTest is Test {
    Router internal router;
    address internal owner = makeAddr("owner");
    address internal feeCollector = makeAddr("feeCollector");

    function setUp() public {
        Router implementation = new Router();
        bytes memory initData =
            abi.encodeCall(Router.initialize, (owner, feeCollector, 100, 10_000));

        TransparentUpgradeableProxy proxy =
            new TransparentUpgradeableProxy(address(implementation), owner, initData);

        router = Router(payable(address(proxy)));
    }

    function test_InitializeSetsFeeParams() public view {
        assertEq(router.feeCollector(), feeCollector);
        assertEq(router.feeRate(), 100);
        assertEq(router.feeDenominator(), 10_000);
        assertEq(router.owner(), owner);
    }

    function test_CannotInitializeTwice() public {
        vm.expectRevert();
        router.initialize(owner, feeCollector, 100, 10_000);
    }

    function test_SwapRevertsNotImplemented() public {
        Route[] memory routes = new Route[](1);
        routes[0] = Route({
            kind: RouteKind.V3,
            tokenIn: address(0),
            tokenOut: address(0),
            pool: address(0),
            fee: 0,
            tickSpacing: 0,
            hooks: address(0),
            hookData: "",
            poolManager: address(0),
            poolId: bytes32(0)
        });

        vm.expectRevert(Router.NotImplemented.selector);
        router.swap(routes, address(this), 1 ether, 0, block.timestamp + 60);
    }

    function test_PauseOnlyOwner() public {
        vm.prank(owner);
        router.pause();

        Route[] memory routes = new Route[](0);
        vm.expectRevert();
        router.swap(routes, address(this), 0, 0, block.timestamp + 60);
    }
}
