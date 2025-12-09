// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";
import {SignatureVerifierV2} from "./SignatureVerifierV2.sol";
import {INodeRegistryResolver} from "../../registry-resolver/INodeRegistryResolver.sol";
import {IRegistryEmitter} from "../../registries/IRegistryEmitter.sol";
import {IEnsNameRegistry} from "../../registries/IEnsNameRegistry.sol";
import {IMulticallable} from "../../resolver/IMulticallable.sol";
import {IRegistryControllerProxy} from "../RegistryControllerProxy.sol";

abstract contract ControllerBaseV2 is Ownable, SignatureVerifierV2 {
    INodeRegistryResolver registryResolver;
    IRegistryEmitter emitter;
    IRegistryControllerProxy controllerProxy;
    address public treasury;
    address public resolver;
    address public tokenMetadata;

    constructor(
        address _verifier,
        address _treasury,
        address _tokenMetadata,
        address _registryResolver,
        address _emitter,
        address _resolver,
        address _controllerProxy
    ) Ownable(_msgSender()) SignatureVerifierV2(_verifier) {
        tokenMetadata = _tokenMetadata;
        registryResolver = INodeRegistryResolver(_registryResolver);
        emitter = IRegistryEmitter(_emitter);
        controllerProxy = IRegistryControllerProxy(_controllerProxy);
        treasury = _treasury;
        resolver = _resolver;
    }


    function setTreasury(address _treasury) public onlyOwner {
        treasury = _treasury;
    }

    function setResolver(address _resolver) public onlyOwner {
        resolver = _resolver;
    }

    function setResolverData(bytes[] memory resolverData) internal {
        IMulticallable(resolver).multicall(resolverData);
    }

    function setVerifier(address _verifier, bool allowed) public onlyOwner {
        _setVerifier(_verifier, allowed);
    }

    function transferFunds(
        uint256 price,
        uint256 fees,
        address[] memory paymentReceivers,
        uint256[] memory paymentPercentages
    ) internal {
        uint256 totalPrice = price + fees;
        require(msg.value >= totalPrice, "Insufficient balance");

        // Validate payment receivers and percentages
        require(
            paymentReceivers.length == paymentPercentages.length,
            "Payment receivers and percentages length mismatch"
        );
        require(paymentReceivers.length > 0, "No payment receivers");

        // Validate that percentages sum to 10000 (100.00% in basis points)
        uint256 totalPercentage = 0;
        for (uint256 i = 0; i < paymentPercentages.length; i++) {
            totalPercentage += paymentPercentages[i];
        }
        require(totalPercentage == 10000, "Payment percentages must sum to 10000");

        // Split and transfer price to payment receivers
        if (price > 0) {
            uint256 totalDistributed = 0;
            for (uint256 i = 0; i < paymentReceivers.length; i++) {
                uint256 amount = (price * paymentPercentages[i]) / 10000;
                totalDistributed += amount;
                
                (bool sent, ) = payable(paymentReceivers[i]).call{value: amount}("");
                require(sent, "Could not transfer ETH to payment receiver");
            }
            
            // Handle any rounding remainder
            uint256 remainder = price - totalDistributed;
            if (remainder > 0) {
                (bool sent, ) = payable(paymentReceivers[0]).call{value: remainder}("");
                require(sent, "Could not transfer remainder to payment receiver");
            }
        }

        // Transfer fees to treasury
        if (fees > 0) {
            (bool sentToTreasury, ) = payable(treasury).call{
                value: fees
            }("");
            require(sentToTreasury, "Could not transfer ETH to treasury");
        }

        // Return remainder to sender
        uint256 remainder = msg.value - totalPrice;
        if (remainder > 0) {
            (bool remainderSent, ) = payable(msg.sender).call{value: remainder}(
                ""
            );
            require(remainderSent, "Could not transfer ETH to msg.sender");
        }
    }
}

