# Polkadot Node Troubleshooting

## Common Issues

### Node Not Syncing

**Symptom**: Block height not increasing

**Solutions**:
1. Check peer connections
2. Verify network connectivity
3. Ensure correct chain specification
4. Try warp sync for faster initial sync

```bash
# Check sync status
curl -H "Content-Type: application/json" \
    -d '{"id":1, "jsonrpc":"2.0", "method": "system_syncState", "params":[]}' \
    http://localhost:9933

# Check peers
curl -H "Content-Type: application/json" \
    -d '{"id":1, "jsonrpc":"2.0", "method": "system_peers", "params":[]}' \
    http://localhost:9933
```

### No Peers Connecting

**Symptom**: Peer count stays at 0

**Solutions**:
1. Check firewall allows port 30333
2. Verify bootnodes are accessible
3. Check network configuration
4. Try adding reserved nodes

```bash
# Check network info
curl -H "Content-Type: application/json" \
    -d '{"id":1, "jsonrpc":"2.0", "method": "system_networkState", "params":[]}' \
    http://localhost:9933
```

### Database Corruption

**Symptom**: Node fails to start with database errors

**Solutions**:
1. Stop the node
2. Remove the database directory
3. Restart and resync

```bash
sudo systemctl stop polkadot
rm -rf /var/lib/polkadot/chains/polkadot/db
sudo systemctl start polkadot
```

### Session Keys Not Found

**Symptom**: Validator not producing blocks

**Solutions**:
1. Verify keys are in keystore
2. Re-generate and set session keys
3. Check key types are correct

```bash
# List keystore files
ls -la /var/lib/polkadot/chains/polkadot/keystore/

# Rotate keys
curl -H "Content-Type: application/json" \
    -d '{"id":1, "jsonrpc":"2.0", "method": "author_rotateKeys", "params":[]}' \
    http://localhost:9933
```

### High Memory Usage

**Symptom**: Node consuming too much RAM

**Solutions**:
1. Enable state pruning
2. Reduce database cache
3. Increase system swap

```bash
# Run with pruning
polkadot --state-pruning 256 --blocks-pruning 256
```

### Warp Sync Not Working

**Symptom**: Warp sync fails or is slow

**Solutions**:
1. Ensure sufficient peers
2. Check network connectivity
3. Fall back to full sync if needed

```bash
# Try with explicit sync mode
polkadot --sync warp
```

### Validator Slashed

**Symptom**: Stake reduced, validator removed

**Solutions**:
1. Investigate cause (check for equivocation)
2. Ensure only one validator instance running
3. Fix issues before reactivating

## Performance Tuning

### Recommended Settings

```bash
polkadot \
    --state-pruning 256 \
    --blocks-pruning 256 \
    --db-cache 4096 \
    --execution Native \
    --max-runtime-instances 8
```

### System Settings

Add to /etc/sysctl.conf:
```
net.core.rmem_max = 16777216
net.core.wmem_max = 16777216
```

### File Descriptors

Add to /etc/security/limits.conf:
```
polkadot soft nofile 65535
polkadot hard nofile 65535
```

## Useful Commands

```bash
# Node version
polkadot --version

# Check health
curl -H "Content-Type: application/json" \
    -d '{"id":1, "jsonrpc":"2.0", "method": "system_health", "params":[]}' \
    http://localhost:9933

# Get node identity
curl -H "Content-Type: application/json" \
    -d '{"id":1, "jsonrpc":"2.0", "method": "system_localPeerId", "params":[]}' \
    http://localhost:9933

# Get chain info
curl -H "Content-Type: application/json" \
    -d '{"id":1, "jsonrpc":"2.0", "method": "system_chain", "params":[]}' \
    http://localhost:9933

# Check pending extrinsics
curl -H "Content-Type: application/json" \
    -d '{"id":1, "jsonrpc":"2.0", "method": "author_pendingExtrinsics", "params":[]}' \
    http://localhost:9933

# View logs
journalctl -u polkadot -f
```

## Runtime Upgrades

Polkadot performs forkless runtime upgrades. Your node will automatically:
1. Detect new runtime
2. Download and compile
3. Switch at specified block

No manual intervention needed for runtime upgrades.

## Log Locations

- Systemd logs: `journalctl -u polkadot`
- Prometheus metrics: `http://localhost:9615/metrics`
- Telemetry: `https://telemetry.polkadot.io`
