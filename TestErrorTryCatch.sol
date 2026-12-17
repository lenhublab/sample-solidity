pragma solidity ^0.8.0;
import "hardhat/console.sol";

/**
 * 测试目标：
 * 根据 Solidity 官方文档，内置的Error(string)和Panic(uint256)有着明确的分工：
 * 1.Error(string)：用于跨合约调用出现的“常规”的错误。这类错误通常是可预见的，例如用户输入无效、外部调用失败或余额不足等。Error 异常通常由 require 或 revert 语句触发，并可以选择性地携带一个 string 类型的错误信息。。
 * 2.Panic(uint256)：用于“无错误的代码中不应该出现”的错误。这类错误被视为合约内部的严重故障或 bug，比如算术溢出、数组越界或除以零。Panic 异常主要通过 assert 函数或编译器在特定情况下的自动检查产生。它会携带一个 uint256 类型的错误码，用于精确指示错误的种类。
 *
 * Test Objective:
 * According to the official Solidity documentation, the built-in `Error(string)` and `Panic(uint256)` serve distinct purposes:
 * 1.`Error(string)`: Used for cross-contract calls. These errors are generally foreseeable—for instance, invalid user input, a failed external call, or insufficient balance. They are typically triggered by `require` statements.
 * 2.`Panic(uint256)`: Used for errors that "should never occur in bug-free code." These represent serious internal failures or bugs within a contract, such as arithmetic overflows, out-of-bounds array access, or division by zero. They are typically triggered by `assert` statements or checks automatically inserted by the compiler.
 */
interface ICounter {
    function count() external;
}

contract TryCatchOnError {
    uint public y; 
    error Zero();

    function myFunc(uint x) public returns (uint) {
        // require(x != 0, "require failed");
        if (x == 0) revert Zero();

        if (x == 1) {
            // revert  a message
            revert("error when 1 ");
        }

        if (x == 2) {
            uint256 b = 0;
            x / b;   // panic
        } 

        if (x == 3) {
            // revert without a message
            revert();
        } 

        if (x == 4) { // if gas = 50000 will out-of-gas
            while(y < 1000) {  //  need about 600k gas
                y += 1;
            }
        }
        return y;
    }
    
    string public errMsg;
    bytes public errBytes;
    uint public errCode;

    function tryCatchExternalCall(uint _i) public {
        // foo.myFunc(_i);
        try this.myFunc{gas: 50000}(_i) returns (uint result) {
            y = result;
        } catch Panic(uint256 errorCode) {  // 处理非法操作，  assert 错误
            //<-- handle Panic errors
            errCode = errorCode;
            console.log("error occurred with this error code: ", errorCode);
        } catch Error(string memory reason) { //  catch revert 处理所有带有原因字符串的回滚
            errMsg = reason;
            console.log("error occured with this reason: ", reason);
        } catch (bytes memory lowLevelData) {  // 处理任意错误，包含自定义错误和没有消息字符串的错误。
            if (lowLevelData.length == 0) {
                // x==3: null revert, lowLevelData length is 0
                console.log("revert without a message occurred");
            } else if (lowLevelData.length == 4 && bytes4(lowLevelData) == Zero.selector) {
                // "0": "bytes: 0xf4560403"
                // x==0: custom error Zero(), lowLevelData length is 4, because the reverted data is 4 byte function selector + 0 byte encoded arguments
                console.log("revert Zero error occurred");
            }
            // you can get errBytes to find the error reason(errBytes length is 0 or 4)
            errBytes = lowLevelData;
            console.log("anyother error");
        }
        // 对错误数据不感兴趣，也可以使用 catch{ } 块， 将捕获来自被调用合约的任何错误
    }

    function testCallCount(address addr) public {
        ICounter(addr).count();
    }


    // 几种捕获不到异常的场景，最后依旧会报错：(1)调用不存在的合约函数，(2)out of gas; 此次程序测试“调用不存在的合约函数”这种场景
    // scenarios where exceptions cannot be caught, ultimately still resulting in errors.
    // (1) Calling a non-existent contract function, (2) running out of gas; this test case covers the scenario of "calling a non-existent contract function."
    function cantCatch(uint cases) public {
        if (cases == 0 ) {
            // ICounter没有函数address()，此时不能用捕获异常来处理这种场景，它会依旧报错
            // ICounter does not have an `address()` function; catching exceptions will not work in this scenario, as it will simply trigger a different error instead.
            try ICounter(address(0x0123)).count() {
            } catch { 

            }
        } else if (cases == 1 ) { 
            try this.myFunc(1) returns (uint result) {
                y = result;
            } catch Error(string memory reason) { 
                console.log("catch then throw");
                revert(); // throw a new error
            } catch {
            }
        } else if (cases == 2 ) { // throw panic but only catch reason error
            try this.myFunc(2) {  // throw panic, but catch reason error, mismatch will lead to an error
            } catch Error(string memory reason) {
            }
        } else if (cases == 4 ) { // set custom gas: 50000
            try this.myFunc(4) returns (uint result) {
                y = result;
            } catch (bytes memory lowLevelData) {
                errBytes = lowLevelData;
                console.log("catch log lowLevelData");
            }
        }

    }

}