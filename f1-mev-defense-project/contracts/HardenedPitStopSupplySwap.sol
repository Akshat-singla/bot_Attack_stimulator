// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";

contract HardenedPitStopSupplySwap {
    IERC20 public tokenA;
    IERC20 public tokenB;
    uint public reserveA;
    uint public reserveB;
    event Swapped(
        address indexed user,
        address indexed tokenIn,
        uint amountIn,
        address indexed tokenOut,
        uint actualAmountOut,
        uint minAmountOutExpected
    );

    constructor(address _tokenA, address _tokenB) {
        tokenA = IERC20(_tokenA);
        tokenB = IERC20(_tokenB);
    }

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

    // --- HARDENED SWAP FUNCTION: INCLUDES SLIPPAGE CONTROL ---
    function swapTokenAForTokenB(uint amountIn, uint minAmountOut) public {
        require(amountIn > 0, "Amount in must be greater than zero");
        require(
            minAmountOut > 0,
            "Minimum amount out must be greater than zero"
        );

        tokenA.transferFrom(msg.sender, address(this), amountIn);

        uint currentReserveA = reserveA;
        uint currentReserveB = reserveB;

        uint actualAmountOut = getAmountOut(
            amountIn,
            currentReserveA,
            currentReserveB
        );

        // *** CRITICAL FIX HERE: SLIPPAGE CHECK ***
        require(
            actualAmountOut >= minAmountOut,
            "Slippage tolerance exceeded or MEV attack detected!"
        );

        reserveA += amountIn;
        reserveB -= actualAmountOut;

        require(
            tokenB.balanceOf(address(this)) >= actualAmountOut,
            "Insufficient contract balance for tokenB"
        );
        tokenB.transfer(msg.sender, actualAmountOut);

        emit Swapped(
            msg.sender,
            address(tokenA),
            amountIn,
            address(tokenB),
            actualAmountOut,
            minAmountOut
        );
    }

    function getAmountOut(
        uint amountIn,
        uint inputReserve,
        uint outputReserve
    ) private pure returns (uint) {
        uint inputAmountWithFee = amountIn * 997;
        uint numerator = inputAmountWithFee * outputReserve;
        uint denominator = (inputReserve * 1000) + inputAmountWithFee;
        return numerator / denominator;
    }

    function getReserves() public view returns (uint, uint) {
        return (reserveA, reserveB);
    }
}
