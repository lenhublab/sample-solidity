// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

/**
 * @notice 商家记录会员消费并发放链上积分。
 * biz scenario: Merchants record member spending and issue on-chain loyalty points.
 *
 * 测试目标：
 * 抽象合约的使用，包括以下关键字：
 * `super`：用于调用父合约中的函数。
 * `virtual`：表示函数可以被重写。
 * `override`：表示函数重写了父合约中的函数。
 *
 * Test Objective:
 * Usage of abstract contracts, including the following keywords:
 * `super`: Used to call functions from a parent contract.
 * `virtual`: Indicates that a function can be overridden.
 * `override`: Indicates that a function overrides a function from a parent contract.
 */
abstract contract LoyaltyProgram {
    address public immutable operator;
    // 会员积分存储在映射里
    // Member Point Storage
    mapping(address => uint256) public points;

    event PointsAdded(address indexed member, uint256 spend, uint256 earned);

    constructor() {
        operator = msg.sender;
    }

    // operator should be tx sender
    modifier onlyOperator() {
        require(msg.sender == operator, "only operator");
        _;
    }

    // 积分方案抽象函数：具体积分方案决定每消费 1 单位获得多少积分。
    // Abstract function for point-based schemes: The specific points scheme determines how many points are earned for every 1 unit of expenditure.
    function pointsPerUnit() public pure virtual returns (uint256);

    // 抽象合约里的公共代码：根据不同等级客户的消费加积分
    // Common code in abstract contracts: awarding loyalty points based on customer spending, with rates varying by customer tier.
    function recordPurchase(address member, uint256 spend)
        external
        virtual
        onlyOperator
        returns (uint256 earned)
    {
        require(member != address(0), "invalid member");
        require(spend > 0, "spend must be positive");

        earned = spend * pointsPerUnit();
        points[member] += earned;
        emit PointsAdded(member, spend, earned);
    }
}

/// @notice 普通会员计划：每消费 1 单位获得 1 积分。
// Standard Membership Program: Earn 1 point for every 1 unit of spending.
contract BasicLoyaltyProgram is LoyaltyProgram {
    function pointsPerUnit() public pure virtual override returns (uint256) {
        return 1;
    }
}

/// @notice 活动期间加倍积分：在基础积分上再增加 1 倍。
// Double points during the promotion: earn an additional 1x points on top of the base points.
contract DoublePointsCampaign is BasicLoyaltyProgram {
    function pointsPerUnit() public pure override returns (uint256) {
        return super.pointsPerUnit() * 2;
    }
}
