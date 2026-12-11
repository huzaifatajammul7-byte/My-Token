// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script, console2} from "forge-std/Script.sol";
import {MyToken} from "../src/MyToken.sol";

/**
 * @title MyTokenScript
 * @notice Deployment script for MyToken.
 * @dev Usage:
 *   Local (Anvil):  forge script script/MyToken.s.sol:MyTokenScript --rpc-url http://127.0.0.1:8545 --broadcast
 *   Sepolia:        forge script script/MyToken.s.sol:MyTokenScript --rpc-url $SEPOLIA_RPC_URL --broadcast --verify
 *
 * Environment variables (never hardcode private keys):
 *   PRIVATE_KEY          - Deployer private key (hex, no 0x prefix preferred by forge)
 *   SEPOLIA_RPC_URL      - Sepolia RPC endpoint
 *   ETHERSCAN_API_KEY    - For verification
 */
contract MyTokenScript is Script {
    // Token parameters - change these as needed
    string public constant NAME = "My Token";
    string public constant SYMBOL = "MTK";
    uint256 public constant INITIAL_SUPPLY = 1_000_000; // 1 million whole tokens

    function setUp() public {}

    function run() public {
        // Load private key from environment. Never hardcode!
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");

        // Start broadcasting transactions
        vm.startBroadcast(deployerPrivateKey);

        // Deploy the token
        MyToken token = new MyToken(NAME, SYMBOL, INITIAL_SUPPLY);

        console2.log("MyToken deployed at:", address(token));
        console2.log("Name:", token.name());
        console2.log("Symbol:", token.symbol());
        console2.log("Decimals:", token.decimals());
        console2.log("Total Supply:", token.totalSupply());
        console2.log("Owner:", token.owner());
        console2.log("Owner balance:", token.balanceOf(token.owner()));

        vm.stopBroadcast();
    }
}
