// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.24;

/// @notice Integration targets for the confirmed Base Sepolia Kittycorn deployment.
library BaseSepolia {
    address internal constant ROUTER = 0xF1676B01efA4A856c61706Aea84f61Cd09FE0017;
    address internal constant BANK = 0x5112831358bB8232244ADf02fe6b0Be5595832d1;
    address internal constant POOL_MANAGER = 0x05E73354cFDd6745C338b50BcFDfA3Aa6fA03408;
}

/// @notice Base: the PoolManager is fixed, the Kittycorn router and Bank come from a deployment manifest.
library Base {
    address internal constant POOL_MANAGER = 0x498581fF718922c3f8e6A244956aF099B2652b2b;
}
