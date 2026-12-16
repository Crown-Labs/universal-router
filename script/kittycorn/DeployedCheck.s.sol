// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.24;

import {Base, BaseSepolia} from './BaseSepolia.sol';
import {Script} from 'forge-std/Script.sol';
import {console2} from 'forge-std/console2.sol';
import {KittycornUniversalRouter, IKittycornActionRouter} from 'contracts/KittycornUniversalRouter.sol';

/// @notice Read-only deployment configuration check. Execution is covered by SOR's local fork check.
contract DeployedCheck is Script {
    /// @notice Verify code and integration target without transactions, keys or token approvals.
    function run() external view {
        address deployed = vm.envAddress('KITTYCORN_UNIVERSAL_ROUTER');
        require(deployed.code.length != 0 && deployed.code.length <= 24576, 'INVALID_ROUTER_CODE');
        KittycornUniversalRouter router = KittycornUniversalRouter(payable(deployed));
        IKittycornActionRouter target = router.kittycornRouter();
        if (block.chainid == 84532) {
            require(address(target) == BaseSepolia.ROUTER, 'KITTYCORN_ROUTER_MISMATCH');
            require(target.bank() == BaseSepolia.BANK, 'BANK_MISMATCH');
            require(target.poolManager() == BaseSepolia.POOL_MANAGER, 'POOL_MANAGER_MISMATCH');
        } else {
            require(block.chainid == 8453, 'BASE_OR_BASE_SEPOLIA_REQUIRED');
            require(address(target) == vm.envAddress('KITTYCORN_ROUTER'), 'KITTYCORN_ROUTER_MISMATCH');
            require(target.bank() == vm.envAddress('KITTYCORN_BANK'), 'BANK_MISMATCH');
            require(target.poolManager() == Base.POOL_MANAGER, 'POOL_MANAGER_MISMATCH');
        }
        require(router.KITTYCORN_SWAP() == 0x41, 'COMMAND_MISMATCH');
        console2.log('== Existing contracts ==');
        console2.log('KittycornUniversalRouter:', deployed);
        console2.log('KittycornRouter:', address(target));
        console2.log('KittycornBank:', target.bank());
        console2.log('PASS: integration configuration');
    }
}
