// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.24;

import {Base, BaseSepolia} from './BaseSepolia.sol';
import {Script} from 'forge-std/Script.sol';
import {console2} from 'forge-std/console2.sol';
import {KittycornUniversalRouter, IKittycornActionRouter} from 'contracts/KittycornUniversalRouter.sol';
import {RouterParameters} from 'contracts/types/RouterParameters.sol';

/// @notice Deploy the current Kittycorn integration on Base Sepolia, or on Base or a fork of it; forge simulates unless
/// --broadcast is supplied.
contract DeployKittycorn is Script {
    /// @notice Use the existing Bank/Router and upstream dependencies; no private key is read by this script.
    /// @return router Newly deployed Universal Router with Kittycorn command 0x41.
    function run() external returns (KittycornUniversalRouter router) {
        RouterParameters memory params;
        address actionRouter;
        address bank;
        if (block.chainid == 84532) {
            params = RouterParameters({
                permit2: 0x000000000022D473030F116dDEE9F6B43aC78BA3,
                weth9: 0x4200000000000000000000000000000000000006,
                v2Factory: 0x7Ae58f10f7849cA6F5fB71b7f45CB416c9204b1e,
                v3Factory: 0x4752ba5DBc23f44D87826276BF6Fd6b1C372aD24,
                pairInitCodeHash: 0x96e8ac4277198ff8b6f785478aa9a39f403cb768dd02cbee326c3e7da348845f,
                poolInitCodeHash: 0xe34f199b19b2b4f47f68442619d555527d244f78a3297ea89325f843f87b8b54,
                v4PoolManager: BaseSepolia.POOL_MANAGER,
                permissionsAdapterFactory: address(0),
                v3NFTPositionManager: 0x27F971cb582BF9E50F397e4d29a5C7A34f11faA2,
                v4PositionManager: 0x4B2C77d209D3405F41a037Ec6c77F7F5b8e2ca80,
                spokePool: address(0)
            });
            actionRouter = BaseSepolia.ROUTER;
            bank = BaseSepolia.BANK;
        } else {
            // A Kittycorn deployment on Base or a fork of it: its router and Bank come from the deployment manifest.
            require(block.chainid == 8453, 'BASE_OR_BASE_SEPOLIA_REQUIRED');
            params = RouterParameters({
                permit2: 0x000000000022D473030F116dDEE9F6B43aC78BA3,
                weth9: 0x4200000000000000000000000000000000000006,
                v2Factory: 0x8909Dc15e40173Ff4699343b6eB8132c65e18eC6,
                v3Factory: 0x33128a8fC17869897dcE68Ed026d694621f6FDfD,
                pairInitCodeHash: 0x96e8ac4277198ff8b6f785478aa9a39f403cb768dd02cbee326c3e7da348845f,
                poolInitCodeHash: 0xe34f199b19b2b4f47f68442619d555527d244f78a3297ea89325f843f87b8b54,
                v4PoolManager: Base.POOL_MANAGER,
                permissionsAdapterFactory: address(0),
                v3NFTPositionManager: 0x03a520b32C04BF3bEEf7BEb72E919cf822Ed34f1,
                v4PositionManager: 0x7C5f5A4bBd8fD63184577525326123B519429bDc,
                spokePool: address(0)
            });
            actionRouter = vm.envAddress('KITTYCORN_ROUTER');
            bank = vm.envAddress('KITTYCORN_BANK');
            require(IKittycornActionRouter(actionRouter).poolManager() == Base.POOL_MANAGER, 'POOL_MANAGER_MISMATCH');
        }
        require(IKittycornActionRouter(actionRouter).bank() == bank, 'BANK_MISMATCH');
        vm.startBroadcast();
        router = new KittycornUniversalRouter(params, actionRouter);
        vm.stopBroadcast();
        console2.log('== Deploy contracts ==');
        console2.log('KittycornRouter:', actionRouter);
        console2.log('KittycornUniversalRouter:', address(router));
    }
}
