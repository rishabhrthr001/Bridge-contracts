// SPDX-License-Identifier: Unlicense
pragma solidity ^0.8.13;

import { Ownable } from "@openzeppelin/contracts/access/Ownable.sol";
import { ERC20 } from "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import { IERC20 } from "@openzeppelin/contracts/token/ERC20/IERC20.sol";

interface IBUSDT is IERC20{
    function mint(address _to , uint _amount)external;
    function burn(address _to , uint _amount)external;
}


contract BridgeBase is Ownable{
    uint public amount;
    address public tokenAddress;

    event Burn(address indexed burner, uint amount);

    mapping(address=>uint) public pendingBalance;

    constructor( address _tokenAddress) Ownable(msg.sender){
        tokenAddress =_tokenAddress;
    }   

    function burn(IBUSDT _tokenAddress, uint _amount) public{
        require(address(_tokenAddress) == tokenAddress);
        _tokenAddress.burn(msg.sender,_amount);

        emit Burn(msg.sender,_amount);
    }

    function withdraw(IBUSDT _tokenAddress, uint _amount) public{
        require(pendingBalance[msg.sender]>= _amount);
        pendingBalance[msg.sender] -= _amount;
        _tokenAddress.mint(msg.sender,_amount);
    }
    
    function depositHappened(address userAccount, uint _amount) public onlyOwner{
        pendingBalance[userAccount] += _amount;
    } 
}