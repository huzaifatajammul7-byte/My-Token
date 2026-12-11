// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";

/**
 * @title MyToken
 * @author Senior Solidity Developer
 * @notice A secure ERC20 token with owner-controlled minting and burning functionality.
 * @dev Inherits from OpenZeppelin ERC20 and Ownable for battle-tested security.
 */
contract MyToken is ERC20, Ownable {
    // ============ Custom Errors ============
    error MyToken__ZeroAddress();
    error MyToken__ZeroAmount();
    error MyToken__InsufficientBalance(uint256 available, uint256 required);

    // ============ Events ============
    // OpenZeppelin already emits Transfer, Approval.
    // We add explicit mint/burn events for clarity (optional, as Transfer(0, to, amount) is standard).
    event Minted(address indexed to, uint256 amount);
    event Burned(address indexed from, uint256 amount);

    /**
     * @notice Constructs the token and mints the initial supply to the deployer (owner).
     * @param name_ The name of the token (e.g. "My Token").
     * @param symbol_ The symbol of the token (e.g. "MTK").
     * @param initialSupply The initial supply in whole tokens (will be scaled by decimals).
     * @dev Decimals default to 18 via OpenZeppelin ERC20.
     */
    constructor(
        string memory name_,
        string memory symbol_,
        uint256 initialSupply
    ) ERC20(name_, symbol_) Ownable(msg.sender) {
        if (initialSupply == 0) revert MyToken__ZeroAmount();
        // Mint initial supply to the owner (deployer)
        _mint(msg.sender, initialSupply * 10 ** decimals());
        emit Minted(msg.sender, initialSupply * 10 ** decimals());
    }

    /**
     * @notice Mints new tokens to a specified address. Only callable by the owner.
     * @param to The address that will receive the minted tokens.
     * @param amount The amount of tokens to mint (in wei / smallest unit).
     */
    function mint(address to, uint256 amount) external onlyOwner {
        if (to == address(0)) revert MyToken__ZeroAddress();
        if (amount == 0) revert MyToken__ZeroAmount();

        _mint(to, amount);
        emit Minted(to, amount);
    }

    /**
     * @notice Burns tokens from the caller's balance.
     * @param amount The amount of tokens to burn (in wei / smallest unit).
     */
    function burn(uint256 amount) external {
        if (amount == 0) revert MyToken__ZeroAmount();
        uint256 balance = balanceOf(msg.sender);
        if (balance < amount) {
            revert MyToken__InsufficientBalance(balance, amount);
        }

        _burn(msg.sender, amount);
        emit Burned(msg.sender, amount);
    }

    /**
     * @notice Burns tokens from a specified address using allowance (or if caller is the address).
     * @param from The address from which tokens will be burned.
     * @param amount The amount of tokens to burn.
     * @dev Requires either msg.sender == from or sufficient allowance.
     */
    function burnFrom(address from, uint256 amount) external {
        if (from == address(0)) revert MyToken__ZeroAddress();
        if (amount == 0) revert MyToken__ZeroAmount();

        uint256 balance = balanceOf(from);
        if (balance < amount) {
            revert MyToken__InsufficientBalance(balance, amount);
        }

        // OpenZeppelin's _spendAllowance handles the allowance check and update
        _spendAllowance(from, msg.sender, amount);
        _burn(from, amount);
        emit Burned(from, amount);
    }

    // ============ View helpers (optional, for convenience) ============
    /**
     * @notice Returns the number of decimals used (always 18).
     */
    function decimals() public pure override returns (uint8) {
        return 18;
    }
}
