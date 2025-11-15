# Chainlink Local Node Setup

> **📖 Important:** Before starting, please read the official [Chainlink Node Fulfilling Requests Guide](https://docs.chain.link/chainlink-nodes/v1/fulfilling-requests) to understand the fundamentals of running Chainlink nodes and fulfilling oracle requests.

A comprehensive guide to run a Chainlink node locally and deploy the necessary contracts on a Hyperledger Besu network.

## Prerequisites

- Docker and Docker Compose
- Foundry toolkit (forge, cast, anvil)
- Git

## Environment Setup

Create a `.env` file inside the `contracts` folder with the following configuration:

```bash
RPC_URL=http://172.16.239.15:8545
PRIVATE_KEY=0xae6ae8e5ccbfb04590405997ee2d52d2b330726137b875053c36d94e974d162f
```

**Note:** The `RPC_URL` should point to your Besu RPC node, and the `PRIVATE_KEY` should be one of the pre-funded accounts from Besu's genesis configuration.

## 1. Start Besu Network

Navigate to the Besu network directory and start the blockchain:

```bash
cd quorum-test-network
./run.sh
```

This will start a local Hyperledger Besu network with pre-funded accounts.

## 2. Start Chainlink Node (First Time Setup)

Start the Chainlink node and PostgreSQL database:

```bash
cd chainlink/docker
docker compose up -d
```

### Initial Configuration

1. Open your browser and go to [http://localhost:6688/signin](http://localhost:6688/signin)
2. Sign in using the credentials found in `chainlink/config/.api`
3. Navigate to [http://localhost:6688/keys](http://localhost:6688/keys) 
4. Copy the node address from the **EVM Chain Accounts** section
5. Update the `nodeAddress` variable in `contracts/script/DeployAll.s.sol` with the copied address

## 3. Deploy Smart Contracts

Install dependencies and deploy all necessary contracts:

```bash
cd contracts
make install
source .env

# Deploy LINK token, Operator, and Consumer contracts
forge script script/DeployAll.s.sol:DeployAll \
  --rpc-url $RPC_URL \
  --private-key $PRIVATE_KEY \
  --broadcast \
  --legacy \
  --slow \
  -vvv
```

This will deploy:
- MockLinkToken (ERC677 compatible)
- ChainlinkOperator contract
- ATestnetConsumer contract

## 4. Create Chainlink Job

### Job Configuration

1. Go to [http://localhost:6688](http://localhost:6688) and log in
2. Navigate to the **Jobs** section
3. Create a new **Direct Request** job using the TOML configuration from [Chainlink documentation](https://docs.chain.link/chainlink-nodes/v1/fulfilling-requests)
4. Update the TOML with your deployed Operator contract address and correct chain ID

### Address Format Fix

If you encounter an EIP55 formatting error like:
```
(12, 1): unmarshal text: "0xa9f8fef0b3df9159f1443427daa79210fceb009c" is not a valid EIP55 formatted address
```

Convert the address to proper checksum format:

```bash
cast to-checksum 0xa9f8fef0b3df9159f1443427daa79210fceb009c
```

### Job ID Format

After creating the job, note the Job ID format:
- **UI Format**: `a3671e68-d4fd-4c64-9481-cebf1c2bec64`
- **Contract Format**: `a3671e68d4fd4c649481cebf1c2bec64` (remove dashes)

## 5. Request External Data

Use the deployed Consumer contract to request Ethereum price data:

### Make a Data Request

```bash
# Replace placeholders with your actual contract addresses and job ID
cast send --rpc-url $RPC_URL --private-key $PRIVATE_KEY \
  <CONSUMER_ADDRESS> \
  "requestEthereumPrice(address,string)" \
  <ORACLE_ADDRESS> \
  "<JOB_ID>"
```

### Query the Result

Check the current price returned by the oracle:

```bash
cast call <CONSUMER_ADDRESS> "currentPrice()(uint256)" --rpc-url $RPC_URL
```

**Note:** The `ORACLE_ADDRESS` is the same as your deployed Operator contract address.

## Troubleshooting

- Ensure the Besu network is running before starting the Chainlink node
- Verify that the Chainlink node is connected to the correct RPC endpoint
- Check that the node address in the deployment script matches the one from the Chainlink UI
- Confirm that all contracts are properly funded with ETH and LINK tokens

## Network Details

- **Besu Chain ID**: 1337
- **Chainlink UI**: http://localhost:6688
- **Besu RPC**: http://172.16.239.15:8545


