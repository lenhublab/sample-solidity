pragma solidity ^0.8.0;


import "https://github.com/OpenZeppelin/openzeppelin-contracts/blob/master/contracts/utils/Address.sol";

/**
 * Test Objective:
 *
 * Refer to address type: https://docs.soliditylang.org/en/v0.9.0/types.html#address
 * The address type comes in two largely identical flavors:
 * 1. address: Holds a 20 byte value (size of an Ethereum address).
 * 2. address payable: Same as address, but with the additional members transfer and send.
 * The idea behind this distinction is that address payable is an address you can send Ether to, while you are not supposed to send Ether to a plain address, for example because it might be a smart contract that was not built to accept Ether.
 *
 * Type conversions:
 * Implicit conversions from address payable to address are allowed, whereas conversions from address to address payable must be explicit via payable(<address>).
 *
 * Test steps:
 * 1. Deploy the contract and set the `Value` to 0.1 or greater;
 * 2. Once deployed, call the `testTransfer()` function, providing the recipient's address as the input parameter;
 * 3. You can call the `balance()` function both before and after executing `testTransfer()` to check the balance, which will allow you to verify the result.
 */
contract TestAddress {

  constructor() payable {

  }

    // 如果合约的余额大于等于10，则给x转10 ether
	function testTrasfer(address payable x) public {
		// convert the current contract instance into an address instance
		address myAddress = address(this);

		// transfer balance from the current contract to the input x address
        if (myAddress.balance >= 10 ether) {
            x.transfer(10 ether);
        }
	}

  	function testCall(address payable x, uint amount) public payable {
		// x.transfer(1 ether);   // 2300
		// x.call{value: amount}(new bytes(0));

		Address.sendValue(x, amount); 
	}

  	function getCode(address x) public view returns (bytes memory) {	
		return x.code;
	}

	function getCodeHash(address x) public view returns (bytes32) {	
		return x.codehash;
	}

  function balance(address addr) public view returns (uint) {
      return addr.balance;
  }

}

