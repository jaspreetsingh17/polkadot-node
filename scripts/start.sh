#!/bin/bash

# Start Polkadot Node

set -e

echo "Starting Polkadot Node..."

# Start via systemd
sudo systemctl start polkadot

# Wait for startup
sleep 15

# Check if running
if systemctl is-active --quiet polkadot; then
    echo "Polkadot node started successfully"
    echo ""
    
    # Check health
    echo "Node Health:"
    HEALTH=$(curl -s -H "Content-Type: application/json" \
        -d '{"id":1, "jsonrpc":"2.0", "method": "system_health", "params":[]}' \
        http://localhost:9933 2>/dev/null)
    
    if [ -n "$HEALTH" ]; then
        PEERS=$(echo $HEALTH | jq -r '.result.peers')
        SYNCING=$(echo $HEALTH | jq -r '.result.isSyncing')
        
        echo "  Peers: ${PEERS}"
        echo "  Syncing: ${SYNCING}"
    fi
    
    # Get sync state
    echo ""
    echo "Sync State:"
    SYNC=$(curl -s -H "Content-Type: application/json" \
        -d '{"id":1, "jsonrpc":"2.0", "method": "system_syncState", "params":[]}' \
        http://localhost:9933 2>/dev/null)
    
    if [ -n "$SYNC" ]; then
        CURRENT=$(echo $SYNC | jq -r '.result.currentBlock')
        HIGHEST=$(echo $SYNC | jq -r '.result.highestBlock')
        
        echo "  Current Block: ${CURRENT}"
        echo "  Highest Block: ${HIGHEST}"
    fi
    
else
    echo "Failed to start Polkadot node"
    sudo journalctl -u polkadot --no-pager -n 50
    exit 1
fi
