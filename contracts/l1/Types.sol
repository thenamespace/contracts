// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

bytes32 constant MINT_CONTEXT = keccak256(
    "MintContext(string label,bytes32 parentNode,address owner,uint256 price,uint256 fee,address paymentReceiver,uint256 expiry,uint256 signatureExpiry,address verifiedMinter,uint32 fuses)"
);

struct MintContext {
    address owner;
    string label;
    bytes32 parentNode;
    uint256 price;
    uint256 fee;
    address paymentReceiver;
    uint64 expiry;
    uint256 signatureExpiry;
    address verifiedMinter;
    uint32 fuses;
}

bytes32 constant MINT_CONTEXT_V2 = keccak256(
    "MintContextV2(string label,bytes32 parentNode,address owner,uint256 price,uint256 fee,address[] paymentReceivers,uint256[] paymentPercentages,uint256 expiry,uint256 signatureExpiry,address verifiedMinter,uint32 fuses)"
);

struct MintContextV2 {
    address owner;
    string label;
    bytes32 parentNode;
    uint256 price;
    uint256 fee;
    address[] paymentReceivers;
    uint256[] paymentPercentages;
    uint64 expiry;
    uint256 signatureExpiry;
    address verifiedMinter;
    uint32 fuses;
}