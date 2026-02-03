# Polkadot Node Deployment

Complete guide for deploying a Polkadot full node or validator.

## Overview

Polkadot is a heterogeneous multi-chain protocol enabling cross-chain transfers and interoperability. This repository provides configuration and scripts for running a Polkadot node using the official Rust implementation.

## Requirements

- Ubuntu 22.04 LTS or Debian 12
- 4 CPU cores (8 recommended for validators)
- 16GB RAM (32GB recommended)
- 1TB SSD storage
- Stable network connection

## Architecture

```
                    +------------------+
                    |   Relay Chain    |
                    |   (Polkadot)     |
                    +--------+---------+
                             |
            +----------------+----------------+
            |                |                |
     +------+------+  +------+------+  +------+------+
     |  Parachain  |  |  Parachain  |  |  Parachain  |
     |     #1      |  |     #2      |  |     #3      |
     +-------------+  +-------------+  +-------------+
```

## Quick Start

```bash
git clone https://github.com/your-username/polkadot-node.git
cd polkadot-node
chmod +x scripts/install.sh
./scripts/install.sh
```

## Directory Structure

```
.
├── config/
│   └── node-config.json
├── scripts/
│   ├── install.sh
│   ├── start.sh
│   ├── setup-validator.sh
│   └── monitor.sh
├── docker/
│   └── docker-compose.yml
├── systemd/
│   └── polkadot.service
└── docs/
    ├── validator.md
    └── troubleshooting.md
```

## Node Types

### Full Node
- Stores blockchain data
- Verifies all blocks
- Provides RPC access
- Does not participate in consensus

### Archive Node
- Stores all historical states
- Required for indexers
- Higher storage requirements

### Validator
- Participates in consensus
- Requires bonded DOT
- Earns staking rewards
- Must maintain high uptime

### Collator
- Produces parachain blocks
- Submits to relay chain validators

## Ports

| Port | Purpose |
|------|---------|
| 30333 | P2P networking |
| 9933 | HTTP RPC (legacy) |
| 9944 | WebSocket RPC |
| 9615 | Prometheus metrics |

## Networks

- **Polkadot**: Main production network
- **Kusama**: Canary network for testing
- **Westend**: Test network

## License

MIT License
