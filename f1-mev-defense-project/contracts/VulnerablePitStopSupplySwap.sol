// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";

contract VulnerablePitStopSupplySwap {
    IERC20 public tokenA; // e.g., FUEL
    IERC20 public tokenB; // e.g., TYRE

    uint public reserveA; // Reserve for tokenA
    uint public reserveB; // Reserve for tokenB

    event Swapped(
        address indexed user,
        address indexed tokenIn,
        uint amountIn,
        address indexed tokenOut,
        uint amountOut
    );

    constructor(address _tokenA, address _tokenB) {
        tokenA = IERC20(_tokenA);
        tokenB = IERC20(_tokenB);
    }

    // Function to initialize reserves (provide initial liquidity to the pool)
    function initializeReserves(uint _amountA, uint _amountB) public {
        require(reserveA == 0 && reserveB == 0, "Reserves already initialized");
        require(
            _amountA > 0 && _amountB > 0,
            "Initial reserves must be greater than zero"
        );

        tokenA.transferFrom(msg.sender, address(this), _amountA);
        tokenB.transferFrom(msg.sender, address(this), _amountB);

        reserveA = _amountA;
        reserveB = _amountB;
    }

    // --- VULNERABLE SWAP FUNCTION: MISSING SLIPPAGE CONTROL ---
    function swapTokenAForTokenB(uint amountIn) public {
        require(amountIn > 0, "Amount in must be greater than zero");

        tokenA.transferFrom(msg.sender, address(this), amountIn);

        uint currentReserveA = reserveA;
        uint currentReserveB = reserveB;

        uint amountOut = getAmountOut(
            amountIn,
            currentReserveA,
            currentReserveB
        );

        // *** CRITICAL VULNERABILITY HERE: NO REQUIRE(amountOut >= minAmountOut) ***

        reserveA += amountIn;
        reserveB -= amountOut;

        require(
            tokenB.balanceOf(address(this)) >= amountOut,
            "Insufficient contract balance for tokenB"
        );
        tokenB.transfer(msg.sender, amountOut);

        emit Swapped(
            msg.sender,
            address(tokenA),
            amountIn,
            address(tokenB),
            amountOut
        );
    }

    function getAmountOut(
        uint amountIn,
        uint inputReserve,
        uint outputReserve
    ) private pure returns (uint) {
        uint inputAmountWithFee = amountIn * 997; // 0.3% fee
        uint numerator = inputAmountWithFee * outputReserve;
        uint denominator = (inputReserve * 1000) + inputAmountWithFee;
        return numerator / denominator;
    }

    function getReserves() public view returns (uint, uint) {
        return (reserveA, reserveB);
    }
}
