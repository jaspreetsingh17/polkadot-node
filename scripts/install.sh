#!/bin/bash

# Polkadot Node Installation Script
# Tested on Ubuntu 22.04 LTS

set -e

POLKADOT_VERSION="1.7.0"
DATA_DIR="/var/lib/polkadot"
CHAIN="polkadot"

echo "Installing Polkadot Node ${POLKADOT_VERSION}..."

# Update system
sudo apt update && sudo apt upgrade -y

# Install dependencies
sudo apt install -y \
    curl \
    wget \
    jq \
    git \
    build-essential \
    clang \
    libssl-dev \
    llvm \
    libudev-dev \
    protobuf-compiler

# Create polkadot user
if ! id "polkadot" &>/dev/null; then
    sudo useradd -r -m -s /bin/bash polkadot
fi

# Create directories
sudo mkdir -p ${DATA_DIR}
sudo mkdir -p /etc/polkadot

# Download Polkadot binary
cd /tmp
wget https://github.com/paritytech/polkadot-sdk/releases/download/polkadot-v${POLKADOT_VERSION}/polkadot
sudo mv polkadot /usr/local/bin/
sudo chmod +x /usr/local/bin/polkadot

# Verify installation
polkadot --version

# Set permissions
sudo chown -R polkadot:polkadot ${DATA_DIR}

# Install systemd service
sudo cp ../systemd/polkadot.service /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable polkadot

# Configure firewall
sudo ufw allow 30333/tcp
sudo ufw allow 30333/udp

echo ""
echo "Installation complete!"
echo ""
echo "Data directory: ${DATA_DIR}"
echo "Chain: ${CHAIN}"
echo ""
echo "Start the node with: sudo systemctl start polkadot"
echo "Check logs with: journalctl -u polkadot -f"
