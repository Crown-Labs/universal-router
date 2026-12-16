# Kittycorn Universal Router

Fork of [Uniswap Universal Router](https://github.com/Uniswap/universal-router), synchronized through `3be05ae`.
The Kittycorn integration supports **Base Sepolia only**. Upstream contract implementations and Foundry tests are retained. Old chain deployment scripts and the duplicate Hardhat/mainnet test harness are removed.

## Architecture

`contracts/KittycornUniversalRouter.sol` extends the upstream router with command `0x41`:

```solidity
abi.encode(address inputToken, uint256 maximumInput, bool payerIsUser, bytes actionPlan)
```

It funds a bounded input through Permit2, delegates the plan to the existing KittycornRouter, clears the allowance, and refunds unused input to the caller. The deployed KittycornRouter handles ERC4626 conversion and settlement. Standard `V4_SWAP` remains unchanged. The caller supplies the action plan's slippage limits and the Universal Router deadline. Use `buildKittycornUniversalMethodParameters` from our SDK instead of manually encoding it.

As with upstream V4 commands, a failed Kittycorn command reverts the execution; `ALLOW_REVERT` does not suppress it. Router balances are transient: `payerIsUser=false` spends funds already in the router and must be used within an atomic command sequence. Do not leave tokens in a permissionless router.

## Build and test

Use Node.js 22+ and Foundry 1.4.4. No private key is needed.

```sh
npm ci --ignore-scripts
git submodule update --init --recursive
make build
make test
npm audit
```

`make test` runs offline upstream and Kittycorn tests, including fuzzed funding/refunds, approval isolation, reentrancy, fee-on-transfer rejection, deadline rollback, and EIP-170 size. Five upstream mainnet fork suites require `FORK_URL` and are excluded from this offline target. They can be run separately with `forge test --isolate` and a mainnet RPC.

The 2026-11-10 follow-up review adds six regression cases: original payer/refund preservation inside sub-plans, rollback of multiple commands, allowed sub-plan failure, direct `ALLOW_REVERT` behavior, funding-token isolation, and Permit2 amount overflow. All 71 offline tests pass, including 256 funding/refund fuzz runs; npm audit reports zero findings. No additional contract change was required by these cases. The Kittycorn contract and compiler-verification source snapshot remain unchanged. This is an integration review, not a formal proof of all upstream commands.

The 2026-11-11 native-ETH review adds native funding/refund fuzzing and rollback on a failing final unwrap minimum. All 73 offline tests pass, with 256 runs for each of the ERC20 and native funding fuzz tests. The sibling SOR executed eight native exact-input/output cases against the existing deployed router on a Base Sepolia fork, including distinct payer/recipient and exact-output refunds. The SDK composes WRAP_ETH / KITTYCORN_SWAP / UNWRAP_WETH; no production contract change or redeployment is needed. Source and creation/runtime hashes still match the compiler evidence below.

For the integration test with actual Permit2, Kittycorn Tokenize rates, and all three deployed Base Sepolia tokens, build the sibling SDK and SOR repositories, then run SOR's `npm run check:fork` on a local Base Sepolia Anvil fork. It restores its snapshots and never sends public transactions.

## Deploy on Base Sepolia

This deploys **only a new KittycornUniversalRouter**. Existing Bank, KittycornRouter, Tokenize contracts, Permit2, and pools are reused. There is no npm package to publish from this repository (`private: true`).

Make loads this repository's `.env` automatically. Set `RPC_BASE_SEPOLIA_FORK_URL` there (see `example.env`), or in your shell. An explicit `rpc=<URL>` overrides it. No `export` command is needed when using `.env`. Use a Foundry keystore named `deployer` for broadcasting; signing still uses `wallet=<name>` rather than `PRIVATE_KEY`.

Simulate first:

```sh
make deploy chain=base-sepolia sender="$(cast wallet address --account deployer)"
```

Broadcast only when ready:

```sh
make deploy chain=base-sepolia broadcast=true wallet=deployer
```

Use the printed address for a read-only check:

```sh
make deploy-check chain=base-sepolia router=<new-universal-router-address>
```

Pass that address as `universalRouter` to SOR/SDK, with a Unix `deadline`. Approve the underlying token to Permit2, then approve this router as the spender through Permit2. The SDK does not reuse old Kittycorn Universal Router addresses.

### On a Kittycorn fork of Base

A fork made by `anvil-fork` has its own Kittycorn deployment and needs its own Universal Router. The router and the
Bank are read from that deployment's manifest, and the command refuses an endpoint that is not a fork's door.

```sh
make deploy chain=anvil-fork rpc=http://<fork host>:8545 manifest=../anvil-fork/outside/deployment.json sender="$(cast wallet address --account deployer)"
make deploy chain=anvil-fork rpc=http://<fork host>:8545 manifest=../anvil-fork/outside/deployment.json broadcast=true wallet=deployer
```

Deploy it right after the fork's Kittycorn deployment, with the same account: the address follows from that account's
transaction count, so a fork that is reset and deployed again in the same order gets the same address.

## Release order

1. Point the deployment scripts at the confirmed Kittycorn Bank proxy and action router in `script/kittycorn/BaseSepolia.sol`.
2. Deploy the Universal Router and run `make deploy-check` on its confirmed address.
3. Update the Base Sepolia registry in the SDK, then build, test and publish the six packages.
4. Update SOR's SDK dependencies and test quote and execution on a Base Sepolia fork before releasing SOR.
5. Update the application's dependencies and Base Sepolia addresses, including the confirmed Universal Router.

## Maintenance scope

Use Foundry as the only Solidity build/test tool. The old Hardhat integration/gas-snapshot suite is no longer maintained here; it remains available at the upstream revision above. This is a deliberate reduction in historical test coverage, not proof that every upstream command is covered. Keep all Foundry tests and run the sibling SOR Base Sepolia execution matrix for Kittycorn changes. npm installs only the three Solidity source packages required by remappings; it is not a deployment/release tool for this repository.

When syncing upstream, review contract and Foundry-test changes independently from tooling/deployment changes. Do not restore removed chain deployment examples or Hardhat dependencies automatically.

## Compiler verification

Solidity 0.8.26 is retained for exact Uniswap dependency pragmas. Its version is in the affected range of the [Yul KnowledgeBase optimizer bug](https://www.soliditylang.org/blog/2026/10/22/solidity-0.8.38-release-announcement/). For this source snapshot, a differential compilation using the original compiler and the isolated fix backport produced identical creation/runtime bytecode for **46 nonempty contracts**, including KittycornUniversalRouter. The wrapper also matches the official-compiler Foundry artifact byte-for-byte and has a **24,193-byte** runtime (383 bytes below EIP-170).

[Evidence](audit/kittycorn-compiler-0.8.26.json) records all 116 source hashes, complete compiler settings, compiler binary hashes, and output hashes. The two native compiler binaries are the exact binaries validated by the eight positive controls in Crown-Labs/kittycorn-contracts `test/audit/compiler-0.8.26.json`. To reproduce, use the sources listed in the evidence, its Standard JSON settings, and those original/backported compilers; compare unmodified creation/runtime hex, including metadata, and the Foundry artifact. Local raw inputs/results are under `/tmp/kittycorn-ur-compiler-audit`. This proves equivalence only for that specific fix and the recorded sources/settings; repeat it after relevant changes.
