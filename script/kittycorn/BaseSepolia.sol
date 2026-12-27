// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.24;

/// @notice Integration targets for the confirmed Base Sepolia Kittycorn deployment.
library BaseSepolia {
    address internal constant ROUTER = 0x2dA7cF7dbfd696c5109d1a40Df7aC84d9547DA71;
    address internal constant BANK = 0xadd7E12272aAcd9a93e976AA052641738E95c49E;
    address internal constant POOL_MANAGER = 0x05E73354cFDd6745C338b50BcFDfA3Aa6fA03408;
}

/// @notice Base: the PoolManager is fixed, the Kittycorn router and Bank come from a deployment manifest.
library Base {
    address internal constant POOL_MANAGER = 0x498581fF718922c3f8e6A244956aF099B2652b2b;
}
