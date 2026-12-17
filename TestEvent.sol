

pragma solidity ^0.8.0;

/**
 * 测试目标：
 * 用重要的转账场景来验证 event 的使用。
 *
 * Test Objective:
 * Use important transfer scenarios to verify the usage of events.
 *
 */
contract TestEvent {

    mapping(address => uint) public deposits;
    // event定义。indexed修饰之后可以方便过滤查询
    // event definition. Using the `indexed` keyword facilitates filtered queries.
    event Deposit(address indexed from, address indexed to, uint value);

    /**
     * 调用了 deposit()函数之后触发事件信息发送，比如：(event msg for example)
     * [
     * {
     * 		"from": "0x25aC879be78CEAC33d9fa8Bc72d1AC8C4d92C7Eb",
     * 		"topic": "0x5548c837ab068cf56a2c2479df0882a4922fd203edb7517321831d95078c5f62",
     * 		"event": "Deposit",
     * 		"args": {
     * 			"0": "0xF463464cCc01FAC2a02029a7cDc89F8a9BAa4332",
     * 			"1": "0xF463464cCc01FAC2a02029a7cDc89F8a9BAa4332",
     * 			"2": "10000"
     * 		}
     * 	}
     * ]
     */
    function deposit(uint value) public {
        // 为了简化测试，给自己充值
        // To simplify testing, deposit to my own account.
        deposits[msg.sender] += value;
        emit Deposit(msg.sender, msg.sender, value);
    }
}
