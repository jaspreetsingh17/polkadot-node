# Polkadot Validator Guide

## Overview

Running a Polkadot validator allows you to participate in block production and finality, earning rewards for securing the network.

## Requirements

### Hardware
- 4+ CPU cores (8 recommended)
- 32GB RAM
- 1TB NVMe SSD
- 500 Mbps network
- Static IP or reliable DNS

### Stake Requirements
- Minimum stake to enter active set varies by era
- Check current requirements at polkadot.js.org/apps

## Validator Setup Process

### 1. Run Synced Full Node

Ensure your node is fully synced before proceeding:

```bash
polkadot \
    --chain polkadot \
    --base-path /var/lib/polkadot \
    --validator \
    --name "my-validator"
```

### 2. Create Stash and Controller Accounts

- **Stash Account**: Holds bonded funds (keep secure, cold storage recommended)
- **Controller Account**: Manages validator operations (needs small balance for fees)

Create accounts using:
- Polkadot.js browser extension
- polkadot-js CLI tools
- Hardware wallet (Ledger)

### 3. Bond DOT

Using Polkadot.js Apps:

1. Go to Network > Staking > Account actions
2. Click "Bond more funds" or "Stash"
3. Enter bond amount
4. Select controller account
5. Choose reward destination

### 4. Generate Session Keys

On your node:

```bash
curl -H "Content-Type: application/json" \
    -d '{"id":1, "jsonrpc":"2.0", "method": "author_rotateKeys", "params":[]}' \
    http://localhost:9933
```

Save the returned hex string.

### 5. Set Session Keys

Using Polkadot.js Apps:

1. Go to Developer > Extrinsics
2. Select your controller account
3. Call: session > setKeys
4. Paste session keys from step 4
5. Submit transaction

### 6. Start Validating

Using Polkadot.js Apps:

1. Go to Network > Staking > Account actions
2. Click "Validate" on your stash
3. Set commission percentage
4. Submit transaction

## Validator Commands

### Run in Validator Mode

```bash
polkadot \
    --chain polkadot \
    --base-path /var/lib/polkadot \
    --validator \
    --name "my-validator" \
    --telemetry-url "wss://telemetry.polkadot.io/submit/ 1"
```

### Check Validator Status

```bash
# Check if producing blocks
curl -H "Content-Type: application/json" \
    -d '{"id":1, "jsonrpc":"2.0", "method": "author_hasSessionKeys", "params":["0x..."]}' \
    http://localhost:9933
```

## Slashing Conditions

| Offense | Slash Amount |
|---------|--------------|
| Unresponsiveness | 0.1% per era (max ~1%) |
| Equivocation (double voting) | Up to 100% |
| Invalid block production | Variable |

## Key Security

### Session Keys Location
```
/var/lib/polkadot/chains/polkadot/keystore/
```

### Backup Strategy
1. Backup keystore directory
2. Store stash account seed phrase securely offline
3. Never share session keys or seed phrases

## High Availability

### Sentry Node Architecture

```
        Internet
            |
    +-------+-------+
    |               |
+---+---+       +---+---+
| Sentry |       | Sentry |
|  Node  |       |  Node  |
+---+---+       +---+---+
    |               |
    +-------+-------+
            |
    +-------+-------+
    |   Validator   |
    +---------------+
```

Configure sentries as reserved nodes:
```bash
polkadot --validator \
    --reserved-nodes "/ip4/SENTRY_IP/tcp/30333/p2p/SENTRY_PEER_ID" \
    --reserved-only
```

## Monitoring

Essential metrics to watch:
- Block production (authored blocks)
- Finality participation
- Session key validity
- Peer connections
- System resources

## Best Practices

1. Never run multiple validators with same keys
2. Use sentry nodes to protect validator
3. Monitor continuously
4. Keep software updated
5. Rotate session keys periodically
6. Test on Kusama or Westend first
