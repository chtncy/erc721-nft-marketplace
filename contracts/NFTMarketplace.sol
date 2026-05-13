// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

/*//////////////////////////////////////////////////////////////
                            IMPORTS
//////////////////////////////////////////////////////////////*/

import "@openzeppelin/contracts/token/ERC721/IERC721.sol";
import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

/*//////////////////////////////////////////////////////////////
                             ERRORS
//////////////////////////////////////////////////////////////*/

error NFTMarketplace__PriceMustBeAboveZero();
error NFTMarketplace__NotApprovedForMarketplace();
error NFTMarketplace__AlreadyListed(address nftContract, uint256 tokenId);
error NFTMarketplace__NotOwner();
error NFTMarketplace__NotListed(address nftContract, uint256 tokenId);
error NFTMarketplace__PriceNotMet(
    address nftContract,
    uint256 tokenId,
    uint256 price
);
error NFTMarketplace__NoProceeds();
error NFTMarketplace__TransferFailed();

/*//////////////////////////////////////////////////////////////
                             CONTRACT
//////////////////////////////////////////////////////////////*/

contract NFTMarketplace is ReentrancyGuard {
    /*//////////////////////////////////////////////////////////////
                               TYPES
    //////////////////////////////////////////////////////////////*/

    struct Listing {
        uint256 price;
        address seller;
    }

    /*//////////////////////////////////////////////////////////////
                              STORAGE
    //////////////////////////////////////////////////////////////*/

    mapping(address nftContract => mapping(uint256 tokenId => Listing))
        private listings;

    mapping(address seller => uint256 proceeds) private sellerProceeds;

    /*//////////////////////////////////////////////////////////////
                               EVENTS
    //////////////////////////////////////////////////////////////*/

    event ItemListed(
        address indexed seller,
        address indexed nftContract,
        uint256 indexed tokenId,
        uint256 price
    );

    event ItemBought(
        address indexed buyer,
        address indexed nftContract,
        uint256 indexed tokenId,
        uint256 price
    );

    event ItemCanceled(
        address indexed seller,
        address indexed nftContract,
        uint256 indexed tokenId
    );

    /*//////////////////////////////////////////////////////////////
                             MODIFIERS
    //////////////////////////////////////////////////////////////*/

    modifier notListed(
        address nftContract,
        uint256 tokenId,
        address owner
    ) {
        Listing memory listing = listings[nftContract][tokenId];

        if (listing.price > 0) {
            revert NFTMarketplace__AlreadyListed(
                nftContract,
                tokenId
            );
        }

        _;
    }

    modifier isOwner(
        address nftContract,
        uint256 tokenId,
        address spender
    ) {
        IERC721 nft = IERC721(nftContract);

        address owner = nft.ownerOf(tokenId);

        if (spender != owner) {
            revert NFTMarketplace__NotOwner();
        }

        _;
    }

    modifier isListed(address nftContract, uint256 tokenId) {
        Listing memory listing = listings[nftContract][tokenId];

        if (listing.price <= 0) {
            revert NFTMarketplace__NotListed(
                nftContract,
                tokenId
            );
        }

        _;
    }

    /*//////////////////////////////////////////////////////////////
                           LIST ITEM
    //////////////////////////////////////////////////////////////*/

    function listItem(
        address nftContract,
        uint256 tokenId,
        uint256 price
    )
        external
        notListed(nftContract, tokenId, msg.sender)
        isOwner(nftContract, tokenId, msg.sender)
    {
        if (price <= 0) {
            revert NFTMarketplace__PriceMustBeAboveZero();
        }

        IERC721 nft = IERC721(nftContract);

        if (nft.getApproved(tokenId) != address(this)) {
            revert NFTMarketplace__NotApprovedForMarketplace();
        }

        listings[nftContract][tokenId] = Listing(
            price,
            msg.sender
        );

        emit ItemListed(
            msg.sender,
            nftContract,
            tokenId,
            price
        );
    }

    /*//////////////////////////////////////////////////////////////
                           BUY ITEM
    //////////////////////////////////////////////////////////////*/

    function buyItem(
        address nftContract,
        uint256 tokenId
    ) external payable nonReentrant isListed(nftContract, tokenId) {
        Listing memory listedItem = listings[nftContract][tokenId];

        if (msg.value < listedItem.price) {
            revert NFTMarketplace__PriceNotMet(
                nftContract,
                tokenId,
                listedItem.price
            );
        }

        sellerProceeds[listedItem.seller] += msg.value;

        delete listings[nftContract][tokenId];

        IERC721(nftContract).safeTransferFrom(
            listedItem.seller,
            msg.sender,
            tokenId
        );

        emit ItemBought(
            msg.sender,
            nftContract,
            tokenId,
            listedItem.price
        );
    }

    /*//////////////////////////////////////////////////////////////
                         CANCEL LISTING
    //////////////////////////////////////////////////////////////*/

    function cancelListing(
        address nftContract,
        uint256 tokenId
    )
        external
        isOwner(nftContract, tokenId, msg.sender)
        isListed(nftContract, tokenId)
    {
        delete listings[nftContract][tokenId];

        emit ItemCanceled(
            msg.sender,
            nftContract,
            tokenId
        );
    }

    /*//////////////////////////////////////////////////////////////
                       WITHDRAW PROCEEDS
    //////////////////////////////////////////////////////////////*/

    function withdrawProceeds() external nonReentrant {
        uint256 proceeds = sellerProceeds[msg.sender];

        if (proceeds <= 0) {
            revert NFTMarketplace__NoProceeds();
        }

        sellerProceeds[msg.sender] = 0;

        (bool success, ) = payable(msg.sender).call{
            value: proceeds
        }("");

        if (!success) {
            revert NFTMarketplace__TransferFailed();
        }
    }

    /*//////////////////////////////////////////////////////////////
                          VIEW FUNCTIONS
    //////////////////////////////////////////////////////////////*/

    function getListing(
        address nftContract,
        uint256 tokenId
    ) external view returns (Listing memory) {
        return listings[nftContract][tokenId];
    }

    function getProceeds(
        address seller
    ) external view returns (uint256) {
        return sellerProceeds[seller];
    }
}