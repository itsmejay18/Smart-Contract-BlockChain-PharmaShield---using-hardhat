// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract PharmaShield {
    struct Batch {
        string batchNumber;
        string manufacturer;
        bool isCounterfeit;
        uint256 timestamp;
    }

    mapping(string => Batch) public batches;

    event BatchRegistered(string batchNumber, string manufacturer);
    event BatchFlagged(string batchNumber);

    function registerBatch(string memory batchNumber, string memory manufacturer) public {
        batches[batchNumber] = Batch(batchNumber, manufacturer, false, block.timestamp);
        emit BatchRegistered(batchNumber, manufacturer);
    }

    function flagCounterfeit(string memory batchNumber) public {
        require(bytes(batches[batchNumber].batchNumber).length > 0, "Batch not found");
        batches[batchNumber].isCounterfeit = true;
        emit BatchFlagged(batchNumber);
    }
}
