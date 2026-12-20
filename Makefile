-include .env

.PHONY: all build test clean install update snapshot format coverage anvil deploy deploy-sepolia deploy-mainnet fund fund-sepolia withdraw withdraw-sepolia help

DEFAULT_ANVIL_KEY := 0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80
ANVIL_RPC_URL := http://127.0.0.1:8545

all: install build

help:
	@echo "Usage:"
	@echo "  make install          Install git submodules"
	@echo "  make build            Compile contracts"
	@echo "  make test             Run unit and integration tests"
	@echo "  make coverage         Run forge coverage"
	@echo "  make snapshot         Create a gas snapshot"
	@echo "  make format           Format Solidity files"
	@echo "  make anvil            Start a local Anvil node"
	@echo "  make deploy           Deploy FundMe to local Anvil"
	@echo "  make deploy-sepolia   Deploy FundMe to Sepolia"
	@echo "  make deploy-mainnet   Deploy FundMe to Ethereum mainnet"
	@echo "  make fund             Fund the latest local FundMe deployment"
	@echo "  make fund-sepolia     Fund the latest Sepolia FundMe deployment"
	@echo "  make withdraw         Withdraw from the latest local FundMe deployment"
	@echo "  make withdraw-sepolia Withdraw from the latest Sepolia FundMe deployment"
	@echo "  make clean            Remove build artifacts"

clean:
	forge clean

install:
	git submodule update --init --recursive

update:
	forge update

build:
	forge build

test:
	forge test

coverage:
	forge coverage

snapshot:
	forge snapshot

format:
	forge fmt

anvil:
	anvil -m 'test test test test test test test test test test test junk' --steps-tracing --block-time 1

deploy:
	forge script script/DeployFundMe.s.sol:DeployFundMe --rpc-url $(ANVIL_RPC_URL) --private-key $(DEFAULT_ANVIL_KEY) --broadcast

deploy-sepolia:
	forge script script/DeployFundMe.s.sol:DeployFundMe --rpc-url $(SEPOLIA_RPC_URL) --private-key $(PRIVATE_KEY) --broadcast --verify --etherscan-api-key $(ETHERSCAN_API_KEY) -vvvv

deploy-mainnet:
	forge script script/DeployFundMe.s.sol:DeployFundMe --rpc-url $(MAINNET_RPC_URL) --private-key $(PRIVATE_KEY) --broadcast --verify --etherscan-api-key $(ETHERSCAN_API_KEY) -vvvv

fund:
	forge script script/Interactions.s.sol:FundFundMe --rpc-url $(ANVIL_RPC_URL) --private-key $(DEFAULT_ANVIL_KEY) --broadcast

fund-sepolia:
	forge script script/Interactions.s.sol:FundFundMe --rpc-url $(SEPOLIA_RPC_URL) --private-key $(PRIVATE_KEY) --broadcast

withdraw:
	forge script script/Interactions.s.sol:WithdrawFundMe --rpc-url $(ANVIL_RPC_URL) --private-key $(DEFAULT_ANVIL_KEY) --broadcast

withdraw-sepolia:
	forge script script/Interactions.s.sol:WithdrawFundMe --rpc-url $(SEPOLIA_RPC_URL) --private-key $(PRIVATE_KEY) --broadcast
