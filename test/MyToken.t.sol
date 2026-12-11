// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test, console2} from "forge-std/Test.sol";
import {MyToken} from "../src/MyToken.sol";

contract MyTokenTest is Test {
    MyToken public token;

    address public owner = address(this);
    address public alice = makeAddr("alice");
    address public bob = makeAddr("bob");
    address public charlie = makeAddr("charlie");

    string public constant NAME = "My Token";
    string public constant SYMBOL = "MTK";
    uint256 public constant INITIAL_SUPPLY = 1_000_000; // 1 million tokens
    uint8 public constant DECIMALS = 18;
    uint256 public constant INITIAL_SUPPLY_WEI = INITIAL_SUPPLY * 10 ** DECIMALS;

    event Transfer(address indexed from, address indexed to, uint256 value);
    event Approval(address indexed owner, address indexed spender, uint256 value);
    event Minted(address indexed to, uint256 amount);
    event Burned(address indexed from, uint256 amount);

    function setUp() public {
        token = new MyToken(NAME, SYMBOL, INITIAL_SUPPLY);
    }

    // ============ Deployment & Initial Supply Tests ============

    function test_Deployment() public view {
        assertEq(token.name(), NAME);
        assertEq(token.symbol(), SYMBOL);
        assertEq(token.decimals(), DECIMALS);
        assertEq(token.totalSupply(), INITIAL_SUPPLY_WEI);
        assertEq(token.balanceOf(owner), INITIAL_SUPPLY_WEI);
        assertEq(token.owner(), owner);
    }

    function test_InitialSupplyIsMintedToDeployer() public view {
        assertEq(token.balanceOf(address(this)), INITIAL_SUPPLY_WEI);
        assertEq(token.totalSupply(), INITIAL_SUPPLY_WEI);
    }

    function test_RevertWhen_InitialSupplyIsZero() public {
        vm.expectRevert(MyToken.MyToken__ZeroAmount.selector);
        new MyToken(NAME, SYMBOL, 0);
    }

    // ============ Transfer Tests ============

    function test_Transfer() public {
        uint256 amount = 1000 * 10 ** DECIMALS;

        vm.expectEmit(true, true, false, true);
        emit Transfer(owner, alice, amount);

        bool success = token.transfer(alice, amount);
        assertTrue(success);
        assertEq(token.balanceOf(alice), amount);
        assertEq(token.balanceOf(owner), INITIAL_SUPPLY_WEI - amount);
    }

    function test_TransferFullBalance() public {
        uint256 amount = token.balanceOf(owner);
        token.transfer(alice, amount);
        assertEq(token.balanceOf(alice), amount);
        assertEq(token.balanceOf(owner), 0);
    }

    function test_RevertWhen_TransferToZeroAddress() public {
        vm.expectRevert(); // OpenZeppelin ERC20 reverts on zero address
        token.transfer(address(0), 100);
    }

    function test_RevertWhen_TransferInsufficientBalance() public {
        vm.prank(alice);
        vm.expectRevert(); // OpenZeppelin uses custom error or require
        token.transfer(bob, 1);
    }

    // ============ Approve & Allowance Tests ============

    function test_Approve() public {
        uint256 amount = 500 * 10 ** DECIMALS;

        vm.expectEmit(true, true, false, true);
        emit Approval(owner, alice, amount);

        bool success = token.approve(alice, amount);
        assertTrue(success);
        assertEq(token.allowance(owner, alice), amount);
    }

    function test_ApproveOverwrite() public {
        token.approve(alice, 100);
        token.approve(alice, 200);
        assertEq(token.allowance(owner, alice), 200);
    }

    function test_IncreaseDecreaseAllowance() public {
        // OpenZeppelin ERC20 has increaseAllowance / decreaseAllowance helpers in some versions,
        // but core approve is sufficient. We test via approve.
        token.approve(alice, 1000);
        assertEq(token.allowance(owner, alice), 1000);

        // Simulate decrease by setting lower
        token.approve(alice, 400);
        assertEq(token.allowance(owner, alice), 400);
    }

    // ============ transferFrom Tests ============

    function test_TransferFrom() public {
        uint256 amount = 200 * 10 ** DECIMALS;
        token.approve(alice, amount);

        vm.prank(alice);
        bool success = token.transferFrom(owner, bob, amount);

        assertTrue(success);
        assertEq(token.balanceOf(bob), amount);
        assertEq(token.balanceOf(owner), INITIAL_SUPPLY_WEI - amount);
        assertEq(token.allowance(owner, alice), 0);
    }

    function test_TransferFromPartialAllowance() public {
        uint256 approveAmount = 500 * 10 ** DECIMALS;
        uint256 transferAmount = 200 * 10 ** DECIMALS;
        token.approve(alice, approveAmount);

        vm.prank(alice);
        token.transferFrom(owner, bob, transferAmount);

        assertEq(token.allowance(owner, alice), approveAmount - transferAmount);
        assertEq(token.balanceOf(bob), transferAmount);
    }

    function test_RevertWhen_TransferFromInsufficientAllowance() public {
        token.approve(alice, 100);
        vm.prank(alice);
        vm.expectRevert();
        token.transferFrom(owner, bob, 101);
    }

    function test_RevertWhen_TransferFromInsufficientBalance() public {
        token.approve(alice, type(uint256).max);
        // Drain owner balance
        token.transfer(charlie, token.balanceOf(owner));
        vm.prank(alice);
        vm.expectRevert();
        token.transferFrom(owner, bob, 1);
    }

    // ============ Minting Tests ============

    function test_Mint() public {
        uint256 amount = 10_000 * 10 ** DECIMALS;

        vm.expectEmit(true, false, false, true);
        emit Minted(alice, amount);

        token.mint(alice, amount);

        assertEq(token.balanceOf(alice), amount);
        assertEq(token.totalSupply(), INITIAL_SUPPLY_WEI + amount);
    }

    function test_RevertWhen_MintByNonOwner() public {
        vm.prank(alice);
        vm.expectRevert(); // OwnableUnauthorizedAccount
        token.mint(alice, 100);
    }

    function test_RevertWhen_MintToZeroAddress() public {
        vm.expectRevert(MyToken.MyToken__ZeroAddress.selector);
        token.mint(address(0), 100);
    }

    function test_RevertWhen_MintZeroAmount() public {
        vm.expectRevert(MyToken.MyToken__ZeroAmount.selector);
        token.mint(alice, 0);
    }

    // ============ Burning Tests ============

    function test_Burn() public {
        uint256 amount = 1000 * 10 ** DECIMALS;

        vm.expectEmit(true, false, false, true);
        emit Burned(owner, amount);

        token.burn(amount);

        assertEq(token.balanceOf(owner), INITIAL_SUPPLY_WEI - amount);
        assertEq(token.totalSupply(), INITIAL_SUPPLY_WEI - amount);
    }

    function test_RevertWhen_BurnZeroAmount() public {
        vm.expectRevert(MyToken.MyToken__ZeroAmount.selector);
        token.burn(0);
    }

    function test_RevertWhen_BurnInsufficientBalance() public {
        vm.prank(alice); // alice has 0
        vm.expectRevert(
            abi.encodeWithSelector(MyToken.MyToken__InsufficientBalance.selector, 0, 1)
        );
        token.burn(1);
    }

    function test_BurnFrom() public {
        uint256 amount = 500 * 10 ** DECIMALS;
        token.approve(alice, amount);

        vm.prank(alice);
        token.burnFrom(owner, amount);

        assertEq(token.balanceOf(owner), INITIAL_SUPPLY_WEI - amount);
        assertEq(token.totalSupply(), INITIAL_SUPPLY_WEI - amount);
        assertEq(token.allowance(owner, alice), 0);
    }

    function test_RevertWhen_BurnFromZeroAddress() public {
        vm.expectRevert(MyToken.MyToken__ZeroAddress.selector);
        token.burnFrom(address(0), 100);
    }

    function test_RevertWhen_BurnFromInsufficientAllowance() public {
        token.approve(alice, 50);
        vm.prank(alice);
        vm.expectRevert();
        token.burnFrom(owner, 100);
    }

    // ============ Ownership / Access Control Tests ============

    function test_TransferOwnership() public {
        token.transferOwnership(alice);
        assertEq(token.owner(), alice);

        // New owner can mint
        vm.prank(alice);
        token.mint(bob, 100);
        assertEq(token.balanceOf(bob), 100);
    }

    function test_RevertWhen_NonOwnerTransfersOwnership() public {
        vm.prank(alice);
        vm.expectRevert();
        token.transferOwnership(bob);
    }

    // ============ Fuzz Tests ============

    function testFuzz_Transfer(uint256 amount) public {
        amount = bound(amount, 1, token.balanceOf(owner));
        token.transfer(alice, amount);
        assertEq(token.balanceOf(alice), amount);
        assertEq(token.balanceOf(owner), INITIAL_SUPPLY_WEI - amount);
    }

    function testFuzz_Mint(uint256 amount) public {
        amount = bound(amount, 1, type(uint128).max); // avoid overflow on totalSupply
        uint256 prevSupply = token.totalSupply();
        token.mint(alice, amount);
        assertEq(token.balanceOf(alice), amount);
        assertEq(token.totalSupply(), prevSupply + amount);
    }

    function testFuzz_Burn(uint256 amount) public {
        amount = bound(amount, 1, token.balanceOf(owner));
        uint256 prevSupply = token.totalSupply();
        token.burn(amount);
        assertEq(token.balanceOf(owner), INITIAL_SUPPLY_WEI - amount);
        assertEq(token.totalSupply(), prevSupply - amount);
    }

    function testFuzz_ApproveAndTransferFrom(uint256 amount) public {
        amount = bound(amount, 1, token.balanceOf(owner));
        token.approve(alice, amount);

        vm.prank(alice);
        token.transferFrom(owner, bob, amount);

        assertEq(token.balanceOf(bob), amount);
        assertEq(token.allowance(owner, alice), 0);
    }

    // ============ Edge Case Tests ============

    function test_MaxUintApprove() public {
        token.approve(alice, type(uint256).max);
        assertEq(token.allowance(owner, alice), type(uint256).max);

        // transferFrom should not decrease allowance when max
        uint256 amount = 100 * 10 ** DECIMALS;
        vm.prank(alice);
        token.transferFrom(owner, bob, amount);
        // OpenZeppelin does NOT decrease when allowance is type(uint256).max
        assertEq(token.allowance(owner, alice), type(uint256).max);
    }

    function test_MultipleMintsAndBurns() public {
        token.mint(alice, 1000);
        token.mint(bob, 2000);
        assertEq(token.totalSupply(), INITIAL_SUPPLY_WEI + 3000);

        vm.prank(alice);
        token.burn(500);
        assertEq(token.totalSupply(), INITIAL_SUPPLY_WEI + 2500);
    }

    function test_SelfTransfer() public {
        uint256 bal = token.balanceOf(owner);
        token.transfer(owner, 100);
        assertEq(token.balanceOf(owner), bal);
    }
}
