pragma solidity ^0.8.0;

/**
 * Test Objective:
 * receive: The fallback() function will be executed when a contract receives a transfer.
 * callback: The fallback() function will be executed when a function call does not match functions specified in a contract.
 */
contract TestFunctionReceiveCallback {

    uint public called ;
    uint public deposited ;

    // receive() is required, otherwise, transfers cannot be made.
    // metaMask / call function transfer(), or remix / Low level interaction to trigger the execution of the receive() function
    receive() external payable {
        called += 1;
        deposited += msg.value;
    }

    function deposit() public payable {
        deposited += msg.value;
    }

    // the fallback function will be executed when a function call does not match functions specified in a contract.
    // call unexisted function 0x06661abd in remix / Low level interaction to trigger the execution of the fallback()
    fallback() external payable {
        called += 1;
    }
}
