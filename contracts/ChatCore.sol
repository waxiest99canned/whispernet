// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {ZamaEthereumConfig} from "@fhevm/solidity/config/ZamaConfig.sol";
import {euint32} from "@fhevm/solidity/lib/FHE.sol";

// encrypted messaging system
contract ChatCore is ZamaEthereumConfig {
    struct Message {
        address from;
        address to;
        euint32 content;  // encrypted message content
        uint256 timestamp;
        bool read;
    }
    
    mapping(address => mapping(address => Message[])) public conversations;
    mapping(address => address[]) public contacts;
    
    event MessageSent(address indexed from, address indexed to, uint256 timestamp);
    event MessageRead(address indexed from, address indexed to, uint256 messageIndex);
    
    // send encrypted message
    function sendMessage(
        address to,
        euint32 encryptedContent
    ) external {
        require(to != address(0), "Invalid recipient");
        require(to != msg.sender, "Cannot message self");
        
        conversations[msg.sender][to].push(Message({
            from: msg.sender,
            to: to,
            content: encryptedContent,
            timestamp: block.timestamp,
            read: false
        }));
        
        // add to contacts if new
        bool isContact = false;
        for (uint256 i = 0; i < contacts[msg.sender].length; i++) {
            if (contacts[msg.sender][i] == to) {
                isContact = true;
                break;
            }
        }
        if (!isContact) {
            contacts[msg.sender].push(to);
        }
        
        emit MessageSent(msg.sender, to, block.timestamp);
    }
    
    function getMessageCount(address from, address to) external view returns (uint256) {
        return conversations[from][to].length;
    }
    
    function markRead(address from, uint256 messageIndex) external {
        require(conversations[from][msg.sender].length > messageIndex, "Invalid message");
        conversations[from][msg.sender][messageIndex].read = true;
        emit MessageRead(from, msg.sender, messageIndex);
    }
}

