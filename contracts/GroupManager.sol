// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {ZamaEthereumConfig} from "@fhevm/solidity/config/ZamaConfig.sol";
import {euint32} from "@fhevm/solidity/lib/FHE.sol";

// manages encrypted group chats
contract GroupManager is ZamaEthereumConfig {
    struct Group {
        address creator;
        string name;
        address[] members;
        mapping(address => bool) isMember;
    }
    
    struct GroupMessage {
        address sender;
        euint32 content;
        uint256 timestamp;
    }
    
    mapping(uint256 => Group) public groups;
    mapping(uint256 => GroupMessage[]) public groupMessages;
    uint256 public groupCounter;
    
    event GroupCreated(uint256 indexed groupId, address creator);
    event MemberAdded(uint256 indexed groupId, address member);
    event GroupMessageSent(uint256 indexed groupId, address sender);
    
    function createGroup(string memory name) external returns (uint256 groupId) {
        groupId = groupCounter++;
        Group storage group = groups[groupId];
        group.creator = msg.sender;
        group.name = name;
        group.members.push(msg.sender);
        group.isMember[msg.sender] = true;
        
        emit GroupCreated(groupId, msg.sender);
    }
    
    function addMember(uint256 groupId, address member) external {
        Group storage group = groups[groupId];
        require(group.isMember[msg.sender], "Not a member");
        require(!group.isMember[member], "Already a member");
        
        group.members.push(member);
        group.isMember[member] = true;
        emit MemberAdded(groupId, member);
    }
    
    function sendGroupMessage(
        uint256 groupId,
        euint32 encryptedContent
    ) external {
        Group storage group = groups[groupId];
        require(group.isMember[msg.sender], "Not a member");
        
        groupMessages[groupId].push(GroupMessage({
            sender: msg.sender,
            content: encryptedContent,
            timestamp: block.timestamp
        }));
        
        emit GroupMessageSent(groupId, msg.sender);
    }
}

