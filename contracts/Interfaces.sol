// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

/**
 * @dev Interface for the Aave Lending Pool.
 * Used for borrowing, repaying, and checking user account data.
 */
interface IAaveLendingPool {
    function deposit(
        address asset,
        uint256 amount,
        address onBehalfOf,
        uint16 referralCode
    ) external;

    function borrow(
        address asset,
        uint256 amount,
        uint256 interestRateMode,
        uint16 referralCode,
        address onBehalfOf
    ) external;

    function repay(
        address asset,
        uint256 amount,
        uint256 rateMode,
        address onBehalfOf
    ) external returns (uint256);

    function getUserAccountData(
        address user
    )
        external
        view
        returns (
            uint256 totalCollateralETH,
            uint256 totalDebtETH,
            uint256 availableBorrowsETH,
            uint256 currentLiquidationThreshold,
            uint256 ltv,
            uint256 healthFactor
        );
}

/**
 * @dev Interface for Lido's staking contract.
 * Used for staking ETH and receiving stETH.
 */
interface ILido {
    function submit(address referral) external payable returns (uint256);
}

/**
 * @dev Interface for a Decentralized Exchange (DEX) Aggregator.
 * Used for swapping assets (e.g., USDC to ETH or stETH to USDC).
 */
interface IDEX {
    function swapUSDCtoETH(uint256 amountUSDC) external returns (uint256);

    function swapSTETHtoUSDC(uint256 amountSTETH) external returns (uint256);

    function getUSDCAddress() external view returns (address);

    function getETHAddress() external view returns (address);

    function getSTETHAddress() external view returns (address);
}

/**
 * @dev Interface for Chainlink Price Feeds.
 * Used for fetching asset prices (e.g., USDC, ETH, stETH).
 */
interface IChainlinkPriceOracle {
    function getPrice(address asset) external view returns (uint256);
}
