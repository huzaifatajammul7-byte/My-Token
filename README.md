# MyToken - ERC20 Token with Foundry

A complete, production-ready ERC20 token smart contract project built with Foundry and OpenZeppelin.

## Project Structure

```
MyToken/
├── src/
│   └── MyToken.sol          # Main ERC20 token contract
├── test/
│   └── MyToken.t.sol        # Comprehensive unit, fuzz & edge-case tests
├── script/
│   └── MyToken.s.sol        # Deployment script (Anvil + Sepolia)
├── lib/
│   ├── forge-std/           # Foundry standard library
│   └── openzeppelin-contracts/  # OpenZeppelin contracts
├── foundry.toml             # Foundry configuration
├── .env.example             # Environment variables template
└── README.md
```

## Features

- Full ERC20 implementation via OpenZeppelin
- Owner-controlled minting
- Token burning (`burn` and `burnFrom`)
- Access control with Ownable
- Custom errors for gas efficiency
- Events for minting and burning
- 18 decimals
- Comprehensive test suite (unit + fuzz + edge cases)
- Secure deployment scripts (no hardcoded keys)

## Prerequisites (Windows WSL / Ubuntu)

```bash
# Install Foundry
curl -L https://foundry.paradigm.xyz | bash
source ~/.bashrc   # or restart terminal
foundryup

# Verify installation
forge --version
cast --version
anvil --version
```

## Setup Commands

```bash
# Clone / enter the project
cd MyToken

# Install dependencies (if not already present)
forge install foundry-rs/forge-std --no-commit
forge install OpenZeppelin/openzeppelin-contracts --no-commit

# Or if using git submodules already:
git submodule update --init --recursive

# Copy environment template
cp .env.example .env
# Edit .env with your PRIVATE_KEY, SEPOLIA_RPC_URL, ETHERSCAN_API_KEY
```

## Build

```bash
forge build
```

## Test

```bash
# Run all tests
forge test

# Verbose
forge test -vvv

# With gas report
forge test --gas-report

# Specific test
forge test --match-test test_Transfer

# Fuzz tests (default 256 runs, increase for thoroughness)
forge test --fuzz-runs 1000
```

## Local Deployment (Anvil)

```bash
# Terminal 1: Start local chain
anvil

# Terminal 2: Deploy (uses Anvil's default first account private key)
export PRIVATE_KEY=0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80
forge script script/MyToken.s.sol:MyTokenScript \
  --rpc-url http://127.0.0.1:8545 \
  --broadcast \
  -vvvv
```

## Sepolia Deployment

```bash
# Ensure .env is loaded or export variables
source .env   # or set manually

forge script script/MyToken.s.sol:MyTokenScript \
  --rpc-url $SEPOLIA_RPC_URL \
  --broadcast \
  --verify \
  --etherscan-api-key $ETHERSCAN_API_KEY \
  -vvvv
```

### Verification (if not done during deploy)

```bash
forge verify-contract <DEPLOYED_ADDRESS> src/MyToken.sol:MyToken \
  --chain sepolia \
  --etherscan-api-key $ETHERSCAN_API_KEY \
  --constructor-args $(cast abi-encode "constructor(string,string,uint256)" "My Token" "MTK" 1000000)
```

## Contract Overview

### ERC20 Standard Functions (inherited)

| Function | Description |
|----------|-------------|
| `name()` | Returns token name |
| `symbol()` | Returns token symbol |
| `decimals()` | Returns 18 |
| `totalSupply()` | Current circulating supply |
| `balanceOf(address)` | Balance of an account |
| `transfer(address,uint256)` | Transfer tokens |
| `approve(address,uint256)` | Approve spender |
| `allowance(address,address)` | Remaining allowance |
| `transferFrom(address,address,uint256)` | Transfer using allowance |

### Custom Functions

| Function | Access | Description |
|----------|--------|-------------|
| `mint(address to, uint256 amount)` | onlyOwner | Mint new tokens |
| `burn(uint256 amount)` | public | Burn caller's tokens |
| `burnFrom(address from, uint256 amount)` | public | Burn using allowance |

### Constructor

```solidity
constructor(string memory name_, string memory symbol_, uint256 initialSupply)
```

- Mints `initialSupply * 10**18` tokens to the deployer.
- Sets deployer as owner.

## Token Supply Mechanics

- **Initial Supply**: Set at construction, minted to owner.
- **Minting**: Only owner can increase supply via `mint`.
- **Burning**: Anyone can burn their own tokens; `burnFrom` allows burning with allowance.
- Total supply decreases on burn, increases on mint.
- No maximum supply hard-cap (owner controlled).

## Security Notes

- Uses OpenZeppelin's audited ERC20 and Ownable.
- Custom errors instead of require strings (gas efficient).
- Zero-address and zero-amount checks on custom functions.
- Never hardcode private keys; use environment variables.
- Ownable provides single-owner access control (consider Ownable2Step for production upgrades).

## Gas Considerations

OpenZeppelin ERC20 is highly optimized. Custom functions add minimal overhead with custom errors.

## License

MIT
