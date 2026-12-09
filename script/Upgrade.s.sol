// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {Script, console2} from "forge-std/Script.sol";
import {ProxyAdmin} from "@openzeppelin/contracts/proxy/transparent/ProxyAdmin.sol";
import {ITransparentUpgradeableProxy} from "@openzeppelin/contracts/proxy/transparent/TransparentUpgradeableProxy.sol";
import {Router} from "../src/Router.sol";

/// @notice Upgrade proxy to a new Router implementation.
/// @dev Set PROXY and PROXY_ADMIN env vars.
contract UpgradeScript is Script {
    function run() public returns (address newImplementation) {
        address proxy = vm.envAddress("PROXY");
        address proxyAdmin = vm.envAddress("PROXY_ADMIN");

        vm.startBroadcast();
        newImplementation = address(new Router());
        ProxyAdmin(proxyAdmin).upgradeAndCall(
            ITransparentUpgradeableProxy(proxy), newImplementation, bytes("")
        );
        vm.stopBroadcast();

        console2.log("Upgraded proxy:", proxy);
        console2.log("New implementation:", newImplementation);
    }
}
