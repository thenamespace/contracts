// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";
import {SignatureVerifierV2} from "./SignatureVerifierV2.sol";
import {INodeRegistryResolver} from "../../registry-resolver/INodeRegistryResolver.sol";
import {RegistryMinterV2} from "./RegistryMinterV2.sol";
import {RegistryFactoryV2} from "./RegistryFactoryV2.sol";
import {RegistryExpiryExtenderV2} from "./RegistryExpiryExtenderV2.sol";
import {IRegistryEmitter} from "../../registries/IRegistryEmitter.sol";
import {IEnsNameRegistry} from "../../registries/IEnsNameRegistry.sol";
import {IMulticallable} from "../../resolver/IMulticallable.sol";
import {IRegistryControllerProxy} from "../RegistryControllerProxy.sol";
import {ControllerBaseV2} from "./ControllerBaseV2.sol";
import "../../Types.sol";

/**
 * @title NameRegistryControllerV2
 * @dev A registry controller contract responsible for minting subnames, deploying registries,
 * and extending the expiry of existing registries. It verifies off-chain signatures before performing these actions.
 * This contract integrates with several other contracts for its functionalities:
 * - SignatureVerifierV2: Verifies signatures from off-chain backend
 * - RegistryMinterV2: Handles the minting of new subnames with payment splitting
 * - RegistryFactoryV2: Handles the deployment of new name registries
 * - RegistryExpiryExtenderV2: Extends the expiry of registered names with payment splitting
 */
contract NameRegistryControllerV2 is
    Ownable,
    SignatureVerifierV2,
    RegistryMinterV2,
    RegistryFactoryV2,
    RegistryExpiryExtenderV2
{
    constructor(
        address _verifier,
        address _treasury,
        address _tokenMetadata,
        address _registryResolver,
        address _emitter,
        address _resolver,
        address _controllerProxy
    )
        ControllerBaseV2(
            _verifier,
            _treasury,
            _tokenMetadata,
            _registryResolver,
            _emitter,
            _resolver,
            _controllerProxy
        )
    {}

    /**
     * @dev Mints a new subname if the provided context and signature are valid.
     * @param context Minting context containing details of the subname to be minted
     * @param signature Signature from the off-chain backend to verify the context
     * @param resolverData Optional resolver data
     * @param extraData Additional data
     */
    function mint(
        MintContextV2 memory context,
        bytes memory signature,
        bytes[] memory resolverData,
        bytes calldata extraData
    ) external payable {
        verifyMintContextSignature(context, signature);
        _mint(context, resolverData, extraData);
    }

    /**
     * @dev Deploys a new registry if the provided context and signature are valid.
     * @param context Factory context containing details for the registry to be deployed
     * @param signature Signature from the off-chain backend to verify the context
     */
    function deploy(
        FactoryContext memory context,
        bytes memory signature,
        bytes[] memory resolverData
    ) external {
        verifyFactoryContextSignature(context, signature);
        _deploy(context, resolverData);
    }

    /**
     * @dev Extends the expiry of an existing registry if the provided context and signature are valid.
     * @param context Expiry extension context containing details for the registry expiry to be extended
     * @param signature Signature from the off-chain backend to verify the context
     */
    function extendExpiry(
        ExtendExpiryContextV2 memory context,
        bytes memory signature
    ) external payable {
        verifyExtendExpiryContextSignature(context, signature);
        _extendExpiry(context);
    }
}

