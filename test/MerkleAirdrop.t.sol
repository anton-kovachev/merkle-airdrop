// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test, console} from "forge-std/Test.sol";
import {MerkleAirdrop} from "../src/MerkleAirdrop.sol";
import {BagelToken} from "../src/BagelToken.sol";
import {ZkSyncChainChecker} from "lib/foundry-devops/src/ZkSyncChainChecker.sol";
import {DeployMerkleAirdrop} from "../script/DeployMerkleAirdrop.s.sol";

contract MerkleAirdropTest is Test, ZkSyncChainChecker {
    DeployMerkleAirdrop private deployMerkleAirdrop;
    MerkleAirdrop private merkleAirdrop;
    BagelToken private bagelToken;

    bytes32 private constant MERKLE_ROOT =
        0xaa5d581231e596618465a56aa0f5870ba6e20785fe436d5bfb82b08662ccc7c4;

    uint256 private constant AMOUNT_TO_SEND = 100 * 1e18;
    uint256 private constant AMOUNT_TO_CLAIM = 25 * 1e18;

    bytes32 private MERKLE_PROOF_ONE =
        0x0fd7c981d39bece61f7499702bf59b3114a90e66b51ba2c53abdf7b62986c00a;
    bytes32 private MERKLE_PROOF_TWO =
        0xe5ebd1e1b5a5478a944ecab36a9a954ac3b6b8216875f6524caa7a1d87096576;

    bytes32[] private MERKLE_PROOFS = [MERKLE_PROOF_ONE, MERKLE_PROOF_TWO];

    address user;
    uint256 userPrivateKey;

    address gasPayer;

    function setUp() public {
        (user, userPrivateKey) = makeAddrAndKey("user");
        gasPayer = makeAddr("gasPayer");
        if (!isZkSyncChain()) {
            // if (false) {
            deployMerkleAirdrop = new DeployMerkleAirdrop();
            (bagelToken, merkleAirdrop) = deployMerkleAirdrop.run();
        } else {
            bagelToken = new BagelToken();
            merkleAirdrop = new MerkleAirdrop(MERKLE_ROOT, bagelToken);
            bagelToken.mint(address(merkleAirdrop), AMOUNT_TO_SEND);
        }
    }

    function testUserCanClaim() public {
        uint256 startingBalance = bagelToken.balanceOf(user);

        bytes32 messageDigest = merkleAirdrop.getMessageHash(
            user,
            AMOUNT_TO_CLAIM
        );

        // keccak256(
        //     abi.encode(
        //         keccak256("AirdropClaim(address account, uint256 amount)"),
        //         MerkleAirdrop.AirdropClaim({
        //             account: user,
        //             amount: AMOUNT_TO_CLAIM
        //         })
        //     )
        // );

        // vm.prank(user);
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(
            userPrivateKey,
            messageDigest
        );

        vm.prank(gasPayer);
        merkleAirdrop.claim(user, AMOUNT_TO_CLAIM, MERKLE_PROOFS, v, r, s);

        uint256 endingBalance = bagelToken.balanceOf(user);

        console.log(
            "Startingbalance ",
            startingBalance,
            ", EndingBalance ",
            endingBalance
        );

        assertEq(startingBalance + AMOUNT_TO_CLAIM, endingBalance);
    }
}
