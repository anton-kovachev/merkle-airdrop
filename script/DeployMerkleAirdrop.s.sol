// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {Script} from "forge-std/Script.sol";
import {MerkleAirdrop} from "../src/MerkleAirdrop.sol";
import {BagelToken} from "../src/BagelToken.sol";

contract DeployMerkleAirdrop is Script {
    uint256 private constant AMOUNT_TO_TRANSFER = 4 * 25 * 1e18;

    bytes32 private constant MERKLE_ROOT =
        0xaa5d581231e596618465a56aa0f5870ba6e20785fe436d5bfb82b08662ccc7c4;

    function run()
        public
        returns (BagelToken bagelToken, MerkleAirdrop merkleAirdrop)
    {
        vm.startBroadcast();
        bagelToken = new BagelToken();
        merkleAirdrop = new MerkleAirdrop(MERKLE_ROOT, bagelToken);
        bagelToken.mint(bagelToken.owner(), AMOUNT_TO_TRANSFER);
        bagelToken.transfer(address(merkleAirdrop), AMOUNT_TO_TRANSFER);
        vm.stopBroadcast();
    }
}
