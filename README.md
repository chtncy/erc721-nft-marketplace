# ERC721 NFT Marketplace

A production-style NFT marketplace smart contract built with Solidity, Hardhat, OpenZeppelin, and TypeScript.

---

## Features

- List ERC721 NFTs for sale
- Buy listed NFTs
- Cancel NFT listings
- Withdraw seller proceeds
- Listing storage with mappings
- Custom Solidity errors
- Event-based marketplace actions
- Reentrancy protection
- Automated tests with Hardhat
- Sepolia testnet deployment
- Etherscan verified contract

---

## Tech Stack

- Solidity
- Hardhat 3
- OpenZeppelin
- TypeScript
- Ethers.js
- Mocha / Chai

---

## Contract Details

### Contract Name

```text
NFTMarketplace
```

### Contract Address

```text
0xfC1e0dd37CB4875Da76569E3EC8099cd2E51755D
```

### Etherscan

```text
https://sepolia.etherscan.io/address/0xfC1e0dd37CB4875Da76569E3EC8099cd2E51755D#code
```

---

## Smart Contract Features

### Listing NFTs

NFT owners can list their ERC721 tokens for sale after approving the marketplace contract.

### Buying NFTs

Buyers can purchase listed NFTs by paying the listing price.

### Cancel Listing

Sellers can cancel their active listings.

### Seller Proceeds

After a sale, the seller’s ETH proceeds are stored and can be withdrawn.

### Security

The contract uses `ReentrancyGuard`, custom errors, and the withdraw pattern to improve security.

---

## Events

The marketplace emits events for:

- `ItemListed`
- `ItemBought`
- `ItemCanceled`

---

## Test Coverage

The project includes automated tests for:

- Listing NFTs
- Price validation
- Approval validation
- Buying NFTs
- Updating seller proceeds
- Canceling listings
- Withdrawing proceeds
- Revert cases

---

## Install

```bash
npm install
```

---

## Compile

```bash
npx hardhat compile
```

---

## Run Tests

```bash
npx hardhat test
```

---

## Deploy

```bash
npx hardhat run scripts/deploy.ts --network sepolia
```

---

## Verify Contract

```bash
npx hardhat verify --network sepolia CONTRACT_ADDRESS
```

---

## Author

Cihat Tuncay