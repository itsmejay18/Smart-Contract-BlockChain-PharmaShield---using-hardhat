// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract PharmaShield {

    struct Batch {
        string batchId;
        string hashValue;
        address manufacturer;
        bool isValid;
        uint256 createdAt;
    }

    mapping(string => Batch) public batches;

    event BatchRegistered(string batchId, string hashValue, address manufacturer);
    event BatchReportedFake(string batchId);

    // Register a batch (manufacturer)
    function registerBatch(string memory batchId, string memory hashValue) public {
        require(bytes(batches[batchId].batchId).length == 0, "Batch already exists");

        batches[batchId] = Batch({
            batchId: batchId,
            hashValue: hashValue,
            manufacturer: msg.sender,
            isValid: true,
            createdAt: block.timestamp
        });

        emit BatchRegistered(batchId, hashValue, msg.sender);
    }

    // Verify scan
    function verifyBatch(string memory batchId, string memory hashValue) public view returns (bool) {
        Batch memory b = batches[batchId];

        if(bytes(b.batchId).length == 0) return false;
        if(!b.isValid) return false;

        return keccak256(bytes(b.hashValue)) == keccak256(bytes(hashValue));
    }

    // Report fake
    function reportFake(string memory batchId) public {
        require(bytes(batches[batchId].batchId).length != 0, "Batch not found");

        batches[batchId].isValid = false;

        emit BatchReportedFake(batchId);
    }
}
