-include .env

.PHONY: build test deploy deploy-check
chain ?= base-sepolia
rpc ?= $(RPC_BASE_SEPOLIA_FORK_URL)
broadcast ?= false

build: ## Compile contracts
	forge build

test: ## Offline upstream and Kittycorn tests (fork suites require FORK_URL)
	forge test --no-match-contract '^(SwapProxyTest|V2DaiWeth|V2MockMock|V2MockWeth|V2WethApe)$$' --match-path 'test/foundry-tests/*.t.sol' -vv

# chain=anvil-fork: a Kittycorn fork of Base. rpc is the fork's door and manifest the deployment.json of its
# Kittycorn deployment, which names the router and the Bank. The door's /health is the proof that it is a fork:
# real Base answers to the same chain id.
ifeq ($(chain),anvil-fork)
TARGET = KITTYCORN_ROUTER=$$(jq -er .router "$(manifest)") KITTYCORN_BANK=$$(jq -er .bank "$(manifest)")
CHECK = test -f "$(manifest)" || { echo 'Use manifest=<deployment.json of the fork>'; exit 1; }; \
	curl -fsS --max-time 10 "$(rpc)/health" | jq -e '.fork == true and .chainId == 8453' >/dev/null || { echo 'rpc is not the door of a Kittycorn fork. Nothing was sent.'; exit 1; }
else
TARGET =
CHECK = test "$(chain)" = base-sepolia || { echo 'chain is base-sepolia or anvil-fork'; exit 1; }
endif

deploy: ## Simulate; add broadcast=true wallet=<keystore> to deploy. chain=base-sepolia, or chain=anvil-fork rpc=<door> manifest=<deployment.json>
	@test -n "$(rpc)" || { echo 'Set RPC_BASE_SEPOLIA_FORK_URL in .env or use rpc=<URL>'; exit 1; }
	@$(CHECK)
	@test "$(broadcast)" = false -o "$(broadcast)" = true || { echo 'broadcast must be true or false'; exit 1; }
	@if [ "$(broadcast)" = true ] && [ -z "$(wallet)" ]; then echo 'Use wallet=<Foundry keystore name> when broadcasting'; exit 1; fi
	@$(TARGET) forge script script/kittycorn/Deploy.s.sol --rpc-url "$(rpc)" $(if $(sender),--sender "$(sender)") $(if $(wallet),--account "$(wallet)") $(if $(filter true,$(broadcast)),--broadcast,)

deploy-check: ## Read-only validation of router=<deployed address>
	@test -n "$(rpc)" -a -n "$(router)" || { echo 'Set rpc and router=<deployed address>'; exit 1; }
	@$(CHECK)
	@$(TARGET) KITTYCORN_UNIVERSAL_ROUTER="$(router)" forge script script/kittycorn/DeployedCheck.s.sol --rpc-url "$(rpc)"
