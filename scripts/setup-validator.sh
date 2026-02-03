#!/bin/bash

# Polkadot Validator Setup Script
# Guides through the process of setting up a validator

set -e

DATA_DIR="/var/lib/polkadot"
KEYSTORE_PATH="${DATA_DIR}/chains/polkadot/keystore"

echo "Polkadot Validator Setup"
echo "========================"
echo ""
echo "This script will guide you through setting up a Polkadot validator."
echo ""

# Check if node is running and synced
echo "Checking node status..."
HEALTH=$(curl -s -H "Content-Type: application/json" \
    -d '{"id":1, "jsonrpc":"2.0", "method": "system_health", "params":[]}' \
    http://localhost:9933 2>/dev/null)

if [ -z "$HEALTH" ]; then
    echo "ERROR: Node is not running or RPC is not accessible."
    exit 1
fi

SYNCING=$(echo $HEALTH | jq -r '.result.isSyncing')
if [ "$SYNCING" == "true" ]; then
    echo "WARNING: Node is still syncing. Wait for full sync before validating."
fi

echo "Node is accessible."
echo ""

# Generate session keys
echo "Step 1: Generate Session Keys"
echo "-----------------------------"
echo ""
echo "Rotating session keys..."

SESSION_KEYS=$(curl -s -H "Content-Type: application/json" \
    -d '{"id":1, "jsonrpc":"2.0", "method": "author_rotateKeys", "params":[]}' \
    http://localhost:9933)

KEYS=$(echo $SESSION_KEYS | jq -r '.result')

if [ -z "$KEYS" ] || [ "$KEYS" == "null" ]; then
    echo "ERROR: Failed to generate session keys."
    exit 1
fi

echo "Session Keys: ${KEYS}"
echo ""
echo "IMPORTANT: Save these keys! You will need them for the next steps."
echo ""

# Instructions for on-chain setup
echo "Step 2: On-Chain Registration (Manual)"
echo "---------------------------------------"
echo ""
echo "Complete these steps using Polkadot.js Apps (https://polkadot.js.org/apps):"
echo ""
echo "1. Bond your DOT:"
echo "   - Go to Network > Staking > Account actions"
echo "   - Click 'Stash' and bond your DOT"
echo "   - Set controller account"
echo "   - Choose reward destination"
echo ""
echo "2. Set Session Keys:"
echo "   - Go to Network > Staking > Account actions"
echo "   - Click 'Set Session Key'"
echo "   - Paste the session keys: ${KEYS}"
echo ""
echo "3. Validate:"
echo "   - Go to Network > Staking > Account actions"
echo "   - Click 'Validate'"
echo "   - Set your commission percentage"
echo ""
echo "Minimum bond amount for active set varies. Check current era requirements."
echo ""

# Restart node in validator mode
echo "Step 3: Restart Node in Validator Mode"
echo "---------------------------------------"
echo ""
echo "Update the systemd service to include --validator flag"
echo "Then restart: sudo systemctl restart polkadot"
