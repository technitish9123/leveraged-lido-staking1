// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import "./Interfaces.sol";
import "./ReentrancyGuard.sol";
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";

contract LeveragedLidoVault is ReentrancyGuard {
    struct Position {
        uint256 collateralAmount; // USDC collateral
        uint256 debtAmount; // Borrowed USDC
        uint256 stETHAmount; // stETH received after staking
    }

    struct LenderDetails {
        uint256 delegatedAmount; // Amount delegated
        uint256 usedAmount; // Currently used amount
        uint256 minHealthFactor; // Minimum health factor
    }

    address public admin;
    mapping(address => Position) public borrowerPositions;
    mapping(address => LenderDetails) public lenders;

    ILido public lido;
    IAaveLendingPool public lendingPool;
    IDEX public dex;
    IChainlinkPriceOracle public priceOracle;

    event PositionCreated(
        address indexed borrower,
        uint256 collateral,
        uint256 debt
    );
    event LiquidationTriggered(address indexed borrower, uint256 repaidDebt);
    event YieldDeposited(uint256 amount);

    constructor(
        address _lido,
        address _lendingPool,
        address _dex,
        address _priceOracle
    ) {
        admin = msg.sender;
        lido = ILido(_lido);
        lendingPool = IAaveLendingPool(_lendingPool);
        dex = IDEX(_dex);
        priceOracle = IChainlinkPriceOracle(_priceOracle);
    }

    function depositCollateral(uint256 collateralAmount) external {
        // Borrower deposits USDC as collateral
        IERC20 collateral = IERC20(dex.getUSDCAddress());
        collateral.transferFrom(msg.sender, address(this), collateralAmount);

        borrowerPositions[msg.sender].collateralAmount += collateralAmount;
    }

    function createLeveragedPosition(uint256 borrowAmount) external {
        Position storage position = borrowerPositions[msg.sender];

        // Ensure sufficient collateral is deposited
        require(
            position.collateralAmount >= 1000 * 1e6,
            "Insufficient collateral"
        );

        // Borrow from Aave
        lendingPool.borrow(
            dex.getUSDCAddress(),
            borrowAmount,
            2,
            0,
            address(this)
        );
        position.debtAmount += borrowAmount;

        // Swap USDC to ETH
        uint256 ethAmount = dex.swapUSDCtoETH(borrowAmount);

        // Stake ETH in Lido
        uint256 stETHReceived = lido.submit{value: ethAmount}(address(this));
        position.stETHAmount += stETHReceived;

        emit PositionCreated(
            msg.sender,
            position.collateralAmount,
            borrowAmount
        );
    }

    function calculateHealthFactor(
        address borrower
    ) public view returns (uint256) {
        Position memory position = borrowerPositions[borrower];
        uint256 usdcPrice = priceOracle.getPrice(dex.getUSDCAddress());
        uint256 stETHPrice = priceOracle.getPrice(address(lido));

        uint256 totalCollateral = (position.collateralAmount * usdcPrice) +
            (position.stETHAmount * stETHPrice);
        uint256 liquidationThreshold = 80; // 80%

        return (totalCollateral * liquidationThreshold) / position.debtAmount;
    }

    function triggerLiquidation(address borrower) external {
        uint256 healthFactor = calculateHealthFactor(borrower);
        require(healthFactor < 1e18, "Health factor is above threshold");

        Position storage position = borrowerPositions[borrower];

        // Repay debt and liquidate collateral
        uint256 repaidDebt = lendingPool.repay(
            dex.getUSDCAddress(),
            position.debtAmount,
            2,
            borrower
        );
        delete borrowerPositions[borrower];

        emit LiquidationTriggered(borrower, repaidDebt);
    }

    receive() external payable {}
}
