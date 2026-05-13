import { expect } from "chai";
import { network } from "hardhat";

let ethers: any;

describe("NFTMarketplace", function () {
  let marketplace: any;
  let mockNFT: any;

  let deployer: any;
  let seller: any;
  let buyer: any;

  const PRICE = ethers?.parseEther
    ? ethers.parseEther("1")
    : BigInt("1000000000000000000");

  beforeEach(async function () {
    const connection = await network.create();

    ethers = connection.ethers;

    [deployer, seller, buyer] = await ethers.getSigners();

    const MarketplaceFactory = await ethers.getContractFactory(
      "NFTMarketplace",
    );

    marketplace = await MarketplaceFactory.deploy();

    await marketplace.waitForDeployment();

    const MockNFTFactory = await ethers.getContractFactory("MockNFT");

    mockNFT = await MockNFTFactory.deploy();

    await mockNFT.waitForDeployment();

    await mockNFT.mintNFT(seller.address);

    await mockNFT.connect(seller).approve(await marketplace.getAddress(), 1);
  });

  describe("Listing", function () {
    it("should list an NFT successfully", async function () {
      await marketplace
        .connect(seller)
        .listItem(await mockNFT.getAddress(), 1, PRICE);

      const listing = await marketplace.getListing(
        await mockNFT.getAddress(),
        1,
      );

      expect(listing.price).to.equal(PRICE);
      expect(listing.seller).to.equal(seller.address);
    });

    it("should revert if price is zero", async function () {
      await expect(
        marketplace.connect(seller).listItem(await mockNFT.getAddress(), 1, 0),
      ).to.be.revertedWithCustomError(
        marketplace,
        "NFTMarketplace__PriceMustBeAboveZero",
      );
    });

    it("should revert if NFT is not approved", async function () {
      await mockNFT.connect(seller).approve(ethers.ZeroAddress, 1);

      await expect(
        marketplace
          .connect(seller)
          .listItem(await mockNFT.getAddress(), 1, PRICE),
      ).to.be.revertedWithCustomError(
        marketplace,
        "NFTMarketplace__NotApprovedForMarketplace",
      );
    });
  });

  describe("Buying", function () {
    beforeEach(async function () {
      await marketplace
        .connect(seller)
        .listItem(await mockNFT.getAddress(), 1, PRICE);
    });

    it("should allow a buyer to buy NFT", async function () {
      await marketplace.connect(buyer).buyItem(await mockNFT.getAddress(), 1, {
        value: PRICE,
      });

      const newOwner = await mockNFT.ownerOf(1);

      expect(newOwner).to.equal(buyer.address);
    });

    it("should update seller proceeds after sale", async function () {
      await marketplace.connect(buyer).buyItem(await mockNFT.getAddress(), 1, {
        value: PRICE,
      });

      const proceeds = await marketplace.getProceeds(seller.address);

      expect(proceeds).to.equal(PRICE);
    });

    it("should revert if payment is too low", async function () {
      const lowPrice = ethers.parseEther("0.5");

      await expect(
        marketplace.connect(buyer).buyItem(await mockNFT.getAddress(), 1, {
          value: lowPrice,
        }),
      ).to.be.revertedWithCustomError(
        marketplace,
        "NFTMarketplace__PriceNotMet",
      );
    });
  });

  describe("Cancel Listing", function () {
    beforeEach(async function () {
      await marketplace
        .connect(seller)
        .listItem(await mockNFT.getAddress(), 1, PRICE);
    });

    it("should allow seller to cancel listing", async function () {
      await marketplace
        .connect(seller)
        .cancelListing(await mockNFT.getAddress(), 1);

      const listing = await marketplace.getListing(
        await mockNFT.getAddress(),
        1,
      );

      expect(listing.price).to.equal(0);
      expect(listing.seller).to.equal(ethers.ZeroAddress);
    });
  });

  describe("Withdraw Proceeds", function () {
    beforeEach(async function () {
      await marketplace
        .connect(seller)
        .listItem(await mockNFT.getAddress(), 1, PRICE);

      await marketplace.connect(buyer).buyItem(await mockNFT.getAddress(), 1, {
        value: PRICE,
      });
    });

    it("should allow seller to withdraw proceeds", async function () {
      const proceedsBefore = await marketplace.getProceeds(seller.address);

      expect(proceedsBefore).to.equal(PRICE);

      await marketplace.connect(seller).withdrawProceeds();

      const proceedsAfter = await marketplace.getProceeds(seller.address);

      expect(proceedsAfter).to.equal(0);
    });
  });
});
