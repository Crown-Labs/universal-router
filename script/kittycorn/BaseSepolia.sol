// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.24;

/// @notice Integration targets for the confirmed Base Sepolia Kittycorn deployment.
library BaseSepolia {
    address internal constant ROUTER = 0xdb9214c562C2a17DaAA2C067EE2eecEDa3BDa02c;
    address internal constant BANK = 0x1c9aB81d9794af36Bb6Da634ff8524f4EA7445F6;
    address internal constant POOL_MANAGER = 0x05E73354cFDd6745C338b50BcFDfA3Aa6fA03408;
}

/// @notice Base: the PoolManager is fixed, the Kittycorn router and Bank come from a deployment manifest.
library Base {
    address internal constant POOL_MANAGER = 0x498581fF718922c3f8e6A244956aF099B2652b2b;
}
