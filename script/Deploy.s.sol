// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {Script, console2} from "forge-std/Script.sol";
import {TransparentUpgradeableProxy} from "@openzeppelin/contracts/proxy/transparent/TransparentUpgradeableProxy.sol";
import {Router} from "../src/Router.sol";

/// @notice Deploys Router implementation + TransparentUpgradeableProxy.
contract DeployScript is Script {
    function run() public returns (address proxy, address implementation) {
        address owner = vm.envOr("OWNER", msg.sender);
        address feeCollector = vm.envOr("FEE_COLLECTOR", owner);
        uint256 feeRate = vm.envOr("FEE_RATE", uint256(100));
        uint256 feeDenominator = vm.envOr("FEE_DENOMINATOR", uint256(10_000));

        vm.startBroadcast();

        implementation = address(new Router());

        bytes memory initData = abi.encodeCall(
            Router.initialize, (owner, feeCollector, feeRate, feeDenominator)
        );

        // OZ v5: initialOwner becomes ProxyAdmin owner; proxy admin is auto-created.
        proxy = address(new TransparentUpgradeableProxy(implementation, owner, initData));

        vm.stopBroadcast();

        console2.log("Router implementation:", implementation);
        console2.log("Router proxy:", proxy);
        console2.log("Owner / ProxyAdmin owner:", owner);
    }
}
