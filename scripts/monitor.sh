#!/bin/bash

# Polkadot Node Monitoring Script

RPC_URL="http://localhost:9933"

while true; do
    clear
    echo "=========================================="
    echo "       Polkadot Node Monitor"
    echo "=========================================="
    echo ""
    
    # Check if node is running
    if ! systemctl is-active --quiet polkadot; then
        echo "WARNING: Polkadot node is not running!"
        sleep 5
        continue
    fi
    
    echo "Status: Running"
    echo ""
    
    # System Info
    echo "NODE INFO"
    echo "---------"
    
    SYS_NAME=$(curl -s -H "Content-Type: application/json" \
        -d '{"id":1, "jsonrpc":"2.0", "method": "system_name", "params":[]}' \
        ${RPC_URL} 2>/dev/null | jq -r '.result')
    
    SYS_VERSION=$(curl -s -H "Content-Type: application/json" \
        -d '{"id":1, "jsonrpc":"2.0", "method": "system_version", "params":[]}' \
        ${RPC_URL} 2>/dev/null | jq -r '.result')
    
    CHAIN=$(curl -s -H "Content-Type: application/json" \
        -d '{"id":1, "jsonrpc":"2.0", "method": "system_chain", "params":[]}' \
        ${RPC_URL} 2>/dev/null | jq -r '.result')
    
    echo "Name: ${SYS_NAME}"
    echo "Version: ${SYS_VERSION}"
    echo "Chain: ${CHAIN}"
    echo ""
    
    # Health
    echo "HEALTH"
    echo "------"
    
    HEALTH=$(curl -s -H "Content-Type: application/json" \
        -d '{"id":1, "jsonrpc":"2.0", "method": "system_health", "params":[]}' \
        ${RPC_URL} 2>/dev/null)
    
    if [ -n "$HEALTH" ]; then
        PEERS=$(echo $HEALTH | jq -r '.result.peers')
        SYNCING=$(echo $HEALTH | jq -r '.result.isSyncing')
        SHOULD_HAVE_PEERS=$(echo $HEALTH | jq -r '.result.shouldHavePeers')
        
        echo "Peers: ${PEERS}"
        echo "Syncing: ${SYNCING}"
        echo "Should Have Peers: ${SHOULD_HAVE_PEERS}"
    fi
    
    echo ""
    
    # Sync State
    echo "SYNC STATUS"
    echo "-----------"
    
    SYNC=$(curl -s -H "Content-Type: application/json" \
        -d '{"id":1, "jsonrpc":"2.0", "method": "system_syncState", "params":[]}' \
        ${RPC_URL} 2>/dev/null)
    
    if [ -n "$SYNC" ]; then
        STARTING=$(echo $SYNC | jq -r '.result.startingBlock')
        CURRENT=$(echo $SYNC | jq -r '.result.currentBlock')
        HIGHEST=$(echo $SYNC | jq -r '.result.highestBlock')
        
        echo "Starting Block: ${STARTING}"
        echo "Current Block: ${CURRENT}"
        echo "Highest Block: ${HIGHEST}"
        
        if [ "$HIGHEST" != "0" ] && [ "$HIGHEST" != "null" ]; then
            PROGRESS=$(echo "scale=2; $CURRENT * 100 / $HIGHEST" | bc 2>/dev/null || echo "N/A")
            echo "Progress: ${PROGRESS}%"
        fi
    fi
    
    echo ""
    
    # Finalized Block
    echo "FINALITY"
    echo "--------"
    
    FINALIZED=$(curl -s -H "Content-Type: application/json" \
        -d '{"id":1, "jsonrpc":"2.0", "method": "chain_getFinalizedHead", "params":[]}' \
        ${RPC_URL} 2>/dev/null | jq -r '.result')
    
    if [ -n "$FINALIZED" ] && [ "$FINALIZED" != "null" ]; then
        echo "Finalized Head: ${FINALIZED:0:20}..."
    fi
    
    echo ""
    
    # System Resources
    echo "SYSTEM RESOURCES"
    echo "----------------"
    
    POLKADOT_PID=$(pgrep -x polkadot)
    if [ -n "$POLKADOT_PID" ]; then
        ps -p $POLKADOT_PID -o %cpu,%mem,rss --no-headers | while read cpu mem rss; do
            echo "CPU: ${cpu}%"
            echo "Memory: ${mem}%"
            echo "RSS: $((rss/1024)) MB"
        done
    fi
    
    echo ""
    echo "STORAGE"
    echo "-------"
    du -sh /var/lib/polkadot 2>/dev/null | awk '{print "Data: " $1}'
    df -h /var/lib/polkadot | tail -1 | awk '{print "Disk Free: " $4}'
    
    echo ""
    echo "Last updated: $(date)"
    echo "Press Ctrl+C to exit"
    
    sleep 30
done
