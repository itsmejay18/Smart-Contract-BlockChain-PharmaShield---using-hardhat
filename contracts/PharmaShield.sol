// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract PharmaShield {

    struct Batch {
        string batchId;
        string hashValue;
        string metadataHash;
        uint256 manufactureDate;
        uint256 expirationDate;
        string dispatchLocation;
        uint256 manufacturerId;
        address manufacturer;
        bool isValid;
        uint256 createdAt;
    }

    address public owner;

    mapping(string => Batch) public batches;
    mapping(bytes32 => bool) private hashUsed;
    mapping(uint256 => address) public manufacturerWallets;

    event ManufacturerRegistered(uint256 manufacturerId, address wallet);
    event ManufacturerRevoked(uint256 manufacturerId, address wallet);
    event BatchRegistered(
        string batchId,
        string hashValue,
        string metadataHash,
        uint256 manufactureDate,
        uint256 expirationDate,
        string dispatchLocation,
        uint256 manufacturerId,
        address manufacturer
    );
    event BatchReportedFake(string batchId, address reporter);

    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner");
        _;
    }

    modifier onlyManufacturer(uint256 manufacturerId) {
        require(manufacturerWallets[manufacturerId] == msg.sender, "Unauthorized manufacturer");
        _;
    }

    constructor() {
        owner = msg.sender;
    }

    function registerManufacturer(uint256 manufacturerId, address wallet) external onlyOwner {
        require(manufacturerId != 0, "Invalid manufacturerId");
        require(wallet != address(0), "Invalid wallet");

        manufacturerWallets[manufacturerId] = wallet;
        emit ManufacturerRegistered(manufacturerId, wallet);
    }

    function revokeManufacturer(uint256 manufacturerId) external onlyOwner {
        address wallet = manufacturerWallets[manufacturerId];
        require(wallet != address(0), "Manufacturer not registered");

        delete manufacturerWallets[manufacturerId];
        emit ManufacturerRevoked(manufacturerId, wallet);
    }

    // Register a batch (manufacturer)
    function registerBatch(
        string memory batchId,
        string memory hashValue,
        string memory metadataHash,
        uint256 manufactureDate,
        uint256 expirationDate,
        string memory dispatchLocation,
        uint256 manufacturerId
    ) public onlyManufacturer(manufacturerId) {
        require(bytes(batches[batchId].batchId).length == 0, "Batch already exists");
        require(bytes(hashValue).length != 0, "Invalid hash");
        require(bytes(metadataHash).length != 0, "Invalid metadata hash");
        require(manufactureDate != 0, "Invalid manufacture date");
        require(expirationDate > manufactureDate, "Invalid expiration date");
        require(bytes(dispatchLocation).length != 0, "Invalid dispatch location");

        bytes32 hashKey = keccak256(bytes(hashValue));
        require(!hashUsed[hashKey], "Hash already registered");
        hashUsed[hashKey] = true;

        batches[batchId] = Batch({
            batchId: batchId,
            hashValue: hashValue,
            metadataHash: metadataHash,
            manufactureDate: manufactureDate,
            expirationDate: expirationDate,
            dispatchLocation: dispatchLocation,
            manufacturerId: manufacturerId,
            manufacturer: msg.sender,
            isValid: true,
            createdAt: block.timestamp
        });

        emit BatchRegistered(
            batchId,
            hashValue,
            metadataHash,
            manufactureDate,
            expirationDate,
            dispatchLocation,
            manufacturerId,
            msg.sender
        );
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
        Batch storage b = batches[batchId];
        require(bytes(b.batchId).length != 0, "Batch not found");
        require(b.isValid, "Batch already invalid");
        require(msg.sender == b.manufacturer || msg.sender == owner, "Unauthorized reporter");

        b.isValid = false;

        emit BatchReportedFake(batchId, msg.sender);
    }

    function getBatchStatus(string memory batchId) external view returns (
        bool exists,
        bool isValid,
        string memory hashValue,
        string memory metadataHash,
        uint256 manufactureDate,
        uint256 expirationDate,
        string memory dispatchLocation,
        uint256 manufacturerId,
        address manufacturer,
        uint256 createdAt
    ) {
        Batch memory b = batches[batchId];
        exists = bytes(b.batchId).length != 0;
        return (
            exists,
            b.isValid,
            b.hashValue,
            b.metadataHash,
            b.manufactureDate,
            b.expirationDate,
            b.dispatchLocation,
            b.manufacturerId,
            b.manufacturer,
            b.createdAt
        );
    }
}
