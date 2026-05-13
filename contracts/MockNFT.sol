// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import "@openzeppelin/contracts/token/ERC721/ERC721.sol";

contract MockNFT is ERC721 {
    uint256 private tokenCounter;

    constructor() ERC721("Mock NFT", "MNFT") {}

    function mintNFT(address to) external returns (uint256) {
        tokenCounter++;

        uint256 newTokenId = tokenCounter;

        _safeMint(to, newTokenId);

        return newTokenId;
    }
}