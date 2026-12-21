# Foundry Fund Me

This repository is the Foundry Fund Me section of the [Cyfrin Solidity Course](https://updraft.cyfrin.io/courses/foundry/foundry-fund-me/fund-me-project-setup).

- [Foundry Fund Me](#foundry-fund-me)
- [About](#about)
- [Getting Started](#getting-started)
  - [Requirements](#requirements)
  - [Quickstart](#quickstart)
- [Usage](#usage)
  - [Build](#build)
  - [Deploy](#deploy)
  - [Testing](#testing)
  - [Test Coverage](#test-coverage)
- [Deployment to a testnet or mainnet](#deployment-to-a-testnet-or-mainnet)
  - [Scripts](#scripts)
  - [Withdraw](#withdraw)
  - [Estimate gas](#estimate-gas)
- [Makefile](#makefile)
- [Formatting](#formatting)
- [Additional Info](#additional-info)
  - [Project layout](#project-layout)
  - [Network configuration](#network-configuration)
  - [Dependencies](#dependencies)

# About

`FundMe` is a crowdfunding contract. Users can send ETH to the contract, and the owner can later withdraw the collected funds.

Key behavior:

- Donations are priced in USD with a Chainlink ETH/USD data feed.
- Each donation must be worth at least `5 USD`, otherwise the transaction reverts.
- The contract records how much each address funded and keeps a list of funders.
- Only the owner can withdraw.
- Sending ETH directly to the contract also counts as funding, through `receive()` and `fallback()`.

This project also covers Foundry workflows used throughout the course: compiling, testing, scripting, local Anvil deployments, Makefile shortcuts, and testnet deployment with verification.

# Getting Started

## Requirements

- [git](https://git-scm.com/book/en/v2/Getting-Started-Installing-Git)
  - You'll know you did it right if you can run `git --version` and see a response like `git version x.x.x`.
- [Foundry](https://getfoundry.sh/)
  - You'll know you did it right if you can run `forge --version` and see a Foundry version string.
- Make
  - You'll know you did it right if you can run `make --version`.

## Quickstart

```bash
git clone https://github.com/Nathan-bdry/foundry-fund-me.git
cd foundry-fund-me
cp .env.example .env
make
```

`make` installs the git submodules and compiles the contracts.

If you already cloned the repository without submodules, run:

```bash
make install
make build
```

Fill in `.env` only when you are ready to deploy to a live network. Never commit `.env`.

# Usage

## Build

```bash
forge build
```

or:

```bash
make build
```

## Deploy

Start a local Anvil node in one terminal:

```bash
make anvil
```

Then deploy from another terminal:

```bash
make deploy
```

This deploys a mock Chainlink price feed and `FundMe` to `http://127.0.0.1:8545`.

You can also run the deploy script directly:

```bash
forge script script/DeployFundMe.s.sol:DeployFundMe --rpc-url http://127.0.0.1:8545 --private-key 0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80 --broadcast
```

That private key is Anvil's default first account. Use it only on a local chain.

## Testing

The course discusses four test tiers:

1. Unit
2. Integration
3. Forked
4. Staging

This repository includes unit tests and an integration test.

```bash
forge test
```

or:

```bash
make test
```

Run a single test:

```bash
forge test --match-test testFundUpdatesFundedDataStructure
```

Run tests with more logs:

```bash
forge test -vvv
```

Fork Sepolia if you want the tests to read live network state:

```bash
forge test --fork-url $SEPOLIA_RPC_URL
```

## Test Coverage

```bash
forge coverage
```

or:

```bash
make coverage
```

# Deployment to a testnet or mainnet

1. Set up environment variables.

Copy `.env.example` to `.env` and fill in the values:

- `PRIVATE_KEY`: the private key of the deploying account. For development, use a key that has no real funds.
- `SEPOLIA_RPC_URL`: a Sepolia RPC URL, for example from [Alchemy](https://www.alchemy.com/).
- `MAINNET_RPC_URL`: an Ethereum mainnet RPC URL.
- `ETHERSCAN_API_KEY`: used to verify the contract on Etherscan after deployment.

2. Get testnet ETH.

Use a faucet such as [faucets.chain.link](https://faucets.chain.link/) and confirm the ETH arrived in the deploying account.

3. Deploy to Sepolia.

```bash
make deploy-sepolia
```

Equivalent script:

```bash
forge script script/DeployFundMe.s.sol:DeployFundMe --rpc-url $SEPOLIA_RPC_URL --private-key $PRIVATE_KEY --broadcast --verify --etherscan-api-key $ETHERSCAN_API_KEY
```

4. Deploy to mainnet only with a funded production process and a clear reason to do so.

```bash
make deploy-mainnet
```

`HelperConfig` selects the Chainlink feed from the chain ID:

- Ethereum mainnet (`1`): `0x5f4eC3Df9cbd43714FE2740f5E3616155c5b8419`
- Sepolia (`11155111`): `0x694AA1769357215DE4FAC081bf1f309aDC325306`
- Any other chain, including Anvil: a local mock aggregator

## Scripts

After deploying, you can fund or withdraw with Foundry scripts or `cast`.

Fund with a script:

```bash
make fund
make fund-sepolia
```

or:

```bash
forge script script/Interactions.s.sol:FundFundMe --rpc-url $SEPOLIA_RPC_URL --private-key $PRIVATE_KEY --broadcast
```

Fund with `cast`:

```bash
cast send <FUNDME_CONTRACT_ADDRESS> "fund()" --value 0.1ether --private-key $PRIVATE_KEY --rpc-url $SEPOLIA_RPC_URL
```

The interaction scripts look up the most recent `FundMe` deployment for the current chain ID in `broadcast/`.

## Withdraw

Only the owner can withdraw.

```bash
make withdraw
make withdraw-sepolia
```

or:

```bash
forge script script/Interactions.s.sol:WithdrawFundMe --rpc-url $SEPOLIA_RPC_URL --private-key $PRIVATE_KEY --broadcast
```

```bash
cast send <FUNDME_CONTRACT_ADDRESS> "withdraw()" --private-key $PRIVATE_KEY --rpc-url $SEPOLIA_RPC_URL
```

## Estimate gas

```bash
forge snapshot
```

or:

```bash
make snapshot
```

This writes gas usage to `.gas-snapshot`.

# Makefile

| Command | Description |
| --- | --- |
| `make` | Install submodules and compile |
| `make install` | Initialize and update git submodules |
| `make build` | Compile contracts |
| `make test` | Run the test suite |
| `make coverage` | Show test coverage |
| `make snapshot` | Write a gas snapshot |
| `make format` | Format Solidity files |
| `make anvil` | Start a local Anvil node |
| `make deploy` | Deploy to local Anvil |
| `make deploy-sepolia` | Deploy and verify on Sepolia |
| `make deploy-mainnet` | Deploy and verify on Ethereum mainnet |
| `make fund` | Fund the latest local deployment |
| `make fund-sepolia` | Fund the latest Sepolia deployment |
| `make withdraw` | Withdraw from the latest local deployment |
| `make withdraw-sepolia` | Withdraw from the latest Sepolia deployment |
| `make clean` | Remove build artifacts |
| `make help` | List Makefile commands |

The Makefile loads `.env` automatically.

# Formatting

```bash
forge fmt
```

or:

```bash
make format
```

# Additional Info

## Project layout

```text
src/FundMe.sol                 Main crowdfunding contract
src/PriceConverter.sol         Chainlink price conversion library
script/HelperConfig.s.sol      Chain-specific price feed configuration
script/DeployFundMe.s.sol      Deploy script
script/Interactions.s.sol      Fund and withdraw scripts
test/unit/FundMeTest.t.sol     Unit tests
test/integration/              Integration tests
```

## Network configuration

`DeployFundMe` asks `HelperConfig` for the price feed that matches `block.chainid`. That keeps the same deploy script usable on Anvil, Sepolia, and mainnet.

On live networks, `FundMe` reads the official Chainlink ETH/USD feed. On Anvil, the helper deploys `MockV3Aggregator` so tests and local scripts can run without an external oracle.

## Dependencies

This project uses git submodules:

- [forge-std](https://github.com/foundry-rs/forge-std)
- [chainlink-evm](https://github.com/smartcontractkit/chainlink-evm)
- [foundry-devops](https://github.com/Cyfrin/foundry-devops)

Chainlink's Foundry-compatible contracts now live in `smartcontractkit/chainlink-evm`. The remapping in `foundry.toml` points `@chainlink/contracts/` at `lib/chainlink-evm/contracts/`.
