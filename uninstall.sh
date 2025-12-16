#!/bin/bash

# Portainer Uninstallation Script
# Description: Removes Portainer and optionally Docker

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

print_status() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

# Check if running as root
if [ "$EUID" -ne 0 ]; then
    echo -e "${RED}[ERROR]${NC} Please run this script as root or with sudo"
    exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

echo "=========================================="
echo "Portainer Uninstallation"
echo "=========================================="
echo ""

# Stop and remove Portainer
print_status "Stopping Portainer..."
if docker compose version &> /dev/null; then
    docker compose down -v 2>/dev/null || true
elif command -v docker-compose &> /dev/null; then
    docker-compose down -v 2>/dev/null || true
fi

# Remove Portainer container if still exists
docker rm -f portainer 2>/dev/null || true

print_status "Portainer removed successfully!"
echo ""

# Ask about Docker removal
read -p "Do you also want to remove Docker? (y/n) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    print_warning "Removing Docker..."
    apt-get purge -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
    apt-get autoremove -y
    rm -rf /var/lib/docker
    rm -rf /var/lib/containerd
    rm -f /usr/local/bin/docker-compose
    print_status "Docker removed successfully!"
else
    print_status "Docker was kept installed"
fi

echo ""
echo "Uninstallation complete!"
