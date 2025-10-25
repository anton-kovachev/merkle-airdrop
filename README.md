# Merkle Airdrop with EIP-712 Signatures

A gas-efficient, secure token airdrop system using Merkle trees for claiming verification and EIP-712 signatures for gasless transactions.

## 📋 Table of Contents

- [Business Case](#business-case)
- [How It Works](#how-it-works)
- [Technologies Used](#technologies-used)
- [Project Structure](#project-structure)
- [Setup Instructions](#setup-instructions)
- [Usage](#usage)
- [Security Features](#security-features)
- [Caveats & Limitations](#caveats--limitations)
- [Testing](#testing)
- [Deployment](#deployment)

## 🎯 Business Case

### Problem

Traditional airdrops face several challenges:

- **High Gas Costs**: Distributing tokens to thousands of users requires expensive on-chain transactions
- **Capital Lock-up**: Tokens must be sent to all recipients upfront, even if they never claim
- **Scalability Issues**: Cannot efficiently handle airdrops to large numbers of recipients

### Solution

This project implements a **claim-based airdrop** system that:

- ✅ **Reduces Gas Costs**: Uses Merkle proofs for efficient verification (O(log n) instead of O(n))
- ✅ **Saves Capital**: Tokens are only transferred when users actively claim them
- ✅ **Enables Gasless Claims**: Users can sign claims off-chain; relayers pay gas fees
- ✅ **Scales Efficiently**: Can handle millions of recipients with minimal on-chain storage
- ✅ **Prevents Double Claims**: Cryptographically guarantees one claim per address

### Use Cases

- Protocol token distribution to community members
- Reward distribution for early adopters
- Marketing campaigns with token incentives
- Governance token distribution to stakeholders

## 🔧 How It Works

### 1. **Merkle Tree Construction**

- A list of eligible addresses and amounts is hashed into a Merkle tree
- Only the root hash is stored on-chain (32 bytes regardless of recipient count)
- Each recipient can prove eligibility with a Merkle proof

### 2. **EIP-712 Signature Verification**

- Users sign their claim off-chain using their private key
- The signature proves they authorize the claim
- Enables meta-transactions: someone else can submit the claim transaction

### 3. **Claim Process**

```
User → Signs Claim (off-chain)
     → Submits: (address, amount, merkleProof, signature)
     → Contract verifies Merkle proof
     → Contract verifies signature
     → Tokens transferred to user
```

## 🛠 Technologies Used

### Core Framework

- **Foundry** - Modern Ethereum development toolkit
  - Forge: Testing framework
  - Cast: CLI for blockchain interaction
  - Anvil: Local Ethereum node

### Smart Contract Libraries

- **OpenZeppelin Contracts** (v5.x)
  - `ERC20`: Token standard implementation
  - `SafeERC20`: Safe token transfer utilities
  - `MerkleProof`: Merkle tree verification
  - `EIP712`: Typed structured data hashing and signing
  - `ECDSA`: Signature recovery utilities
  - `Ownable`: Access control

### Additional Tools

- **Murky**: Merkle tree generation library for Solidity
- **Foundry DevOps**: Deployment and interaction utilities
- **Solidity 0.8.24**: Latest stable version with built-in overflow protection

## 📁 Project Structure

```
airdrops-and-signatures/
├── src/
│   ├── MerkleAirdrop.sol      # Main airdrop contract with Merkle + EIP-712
│   └── BagelToken.sol          # ERC20 token for airdrop distribution
├── script/
│   ├── DeployMerkleAirdrop.s.sol  # Deployment script
│   ├── GenerateInput.s.sol        # Generate airdrop recipients list
│   ├── MakeMerkle.s.sol          # Build Merkle tree from recipients
│   └── Interact.s.sol            # Interaction scripts for testing
├── test/
│   └── MerkleAirdrop.t.sol    # Comprehensive test suite
├── foundry.toml               # Foundry configuration
└── Makefile                   # Build automation
```

## 🚀 Setup Instructions

### Prerequisites

- Git
- [Foundry](https://book.getfoundry.sh/getting-started/installation)
- Make (optional, for using Makefile commands)

### Installation

1. **Clone the repository**

```bash
git clone https://github.com/yourusername/airdrops-and-signatures.git
cd airdrops-and-signatures
```

2. **Install dependencies**

```bash
forge install
```

3. **Build the project**

```bash
forge build
```

4. **Run tests**

```bash
forge test
```

### ZKSync Support (Optional)

If deploying to ZKSync:

```bash
foundryup-zksync
forge build --zksync
```

## 📖 Usage

### 1. Generate Recipient List

```bash
forge script script/GenerateInput.s.sol:GenerateInput
```

This creates a list of addresses and amounts eligible for the airdrop.

### 2. Build Merkle Tree

```bash
forge script script/MakeMerkle.s.sol:MakeMerkle
```

Generates the Merkle root from the recipient list.

### 3. Deploy Contracts

```bash
forge script script/DeployMerkleAirdrop.s.sol:DeployMerkleAirdrop \
    --rpc-url <RPC_URL> \
    --private-key <PRIVATE_KEY> \
    --broadcast
```

### 4. Claim Tokens

Users can claim their tokens by:

1. Signing a claim message off-chain (EIP-712)
2. Submitting the claim with their Merkle proof
3. Contract verifies both proof and signature
4. Tokens are transferred

```solidity
airdrop.claim(
    account,      // recipient address
    amount,       // token amount
    merkleProof,  // proof of eligibility
    v, r, s       // signature components
);
```

## 🔒 Security Features

### Protection Against Common Attacks

1. **Double Claim Prevention**

   - Mapping tracks claimed addresses
   - Reverts if address already claimed

2. **Signature Verification**

   - EIP-712 ensures structured, domain-separated signatures
   - ECDSA signature recovery validates ownership
   - Prevents signature replay attacks

3. **Merkle Proof Validation**

   - Cryptographically proves eligibility
   - Cannot claim more than allocated amount
   - Cannot claim for another address

4. **Safe Token Transfers**

   - Uses SafeERC20 to handle non-standard tokens
   - Protects against reentrancy

5. **Immutable Critical Data**
   - Merkle root and token address are immutable
   - Prevents post-deployment tampering

## ⚠️ Caveats & Limitations

### Known Limitations

1. **One-Time Claims Only**

   - Each address can only claim once
   - No partial claims or multiple distributions

2. **Fixed Allocation**

   - Merkle root cannot be changed after deployment
   - Requires new contract for updated distributions

3. **Gas Costs for Claimers**

   - While efficient, users still pay gas to claim
   - Mitigated by meta-transaction support (relayer can pay)

4. **Merkle Proof Storage**

   - Users must store/retrieve their own proofs
   - Lost proofs = unable to claim (generate from original data)

5. **EIP-712 Domain Binding**
   - Signatures are bound to specific contract and chain
   - Cannot reuse signatures across deployments

### Best Practices

- **Merkle Tree Generation**: Store the original recipient list securely
- **Proof Distribution**: Provide a frontend or API for users to retrieve proofs
- **Testing**: Always test on testnet before mainnet deployment
- **Verification**: Verify contract source code on block explorer
- **Expiration**: Consider adding a claim deadline for unclaimed tokens

## 🧪 Testing

### Run All Tests

```bash
forge test
```

### Run with Verbosity

```bash
forge test -vvv
```

### Run Specific Test

```bash
forge test --match-test testClaimAirdrop
```

### Gas Report

```bash
forge test --gas-report
```

### Coverage

```bash
forge coverage
```

## 🚢 Deployment

### Deploy to Testnet

```bash
# Set environment variables
export RPC_URL=https://sepolia.infura.io/v3/YOUR_KEY
export PRIVATE_KEY=your_private_key

# Deploy
forge script script/DeployMerkleAirdrop.s.sol:DeployMerkleAirdrop \
    --rpc-url $RPC_URL \
    --private-key $PRIVATE_KEY \
    --broadcast \
    --verify
```

### Deploy to Mainnet

⚠️ **WARNING**: Triple-check all parameters before mainnet deployment!

```bash
forge script script/DeployMerkleAirdrop.s.sol:DeployMerkleAirdrop \
    --rpc-url $MAINNET_RPC_URL \
    --private-key $PRIVATE_KEY \
    --broadcast \
    --verify \
    --slow
```

## 📚 Additional Resources

- [Foundry Documentation](https://book.getfoundry.sh/)
- [OpenZeppelin Contracts](https://docs.openzeppelin.com/contracts/)
- [EIP-712 Specification](https://eips.ethereum.org/EIPS/eip-712)
- [Merkle Trees Explained](https://en.wikipedia.org/wiki/Merkle_tree)

## 📄 License

MIT License - See LICENSE file for details

## 🤝 Contributing

Contributions are welcome! Please open an issue or submit a pull request.

---

Built with ❤️ using Foundry
$ forge script script/Counter.s.sol:CounterScript --rpc-url <your_rpc_url> --private-key <your_private_key>

````

### Cast

```shell
$ cast <subcommand>
````

### Help

```shell
$ forge --help
$ anvil --help
$ cast --help
```
