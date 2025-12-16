#!/bin/bash

# Portainer Installation Script for Ubuntu ARM64 (Parallels on macOS)
# Author: Auto-generated
# Description: Installs Docker and Portainer CE on Ubuntu ARM64

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

print_status() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if running as root
check_root() {
    if [ "$EUID" -ne 0 ]; then
        print_error "Please run this script as root or with sudo"
        exit 1
    fi
}

# Check architecture
check_architecture() {
    ARCH=$(uname -m)
    if [ "$ARCH" != "aarch64" ] && [ "$ARCH" != "arm64" ]; then
        print_warning "This script is designed for ARM64 architecture. Detected: $ARCH"
        read -p "Do you want to continue anyway? (y/n) " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            exit 1
        fi
    fi
    print_status "Architecture: $ARCH"
}

# Update system
update_system() {
    print_status "Updating system packages..."
    apt-get update -y
    apt-get upgrade -y
}

# Install dependencies
install_dependencies() {
    print_status "Installing dependencies..."
    apt-get install -y \
        apt-transport-https \
        ca-certificates \
        curl \
        gnupg \
        lsb-release \
        software-properties-common
}

# Install Docker
install_docker() {
    if command -v docker &> /dev/null; then
        print_status "Docker is already installed"
        docker --version
        return
    fi

    print_status "Installing Docker..."

    # Remove old versions
    apt-get remove -y docker docker-engine docker.io containerd runc 2>/dev/null || true

    # Add Docker's official GPG key
    install -m 0755 -d /etc/apt/keyrings
    curl -fsSL https://download.docker.com/linux/ubuntu/gpg | gpg --dearmor -o /etc/apt/keyrings/docker.gpg
    chmod a+r /etc/apt/keyrings/docker.gpg

    # Set up repository
    echo \
        "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu \
        $(. /etc/os-release && echo "$VERSION_CODENAME") stable" | \
        tee /etc/apt/sources.list.d/docker.list > /dev/null

    # Install Docker Engine
    apt-get update -y
    apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

    # Start and enable Docker
    systemctl start docker
    systemctl enable docker

    print_status "Docker installed successfully"
    docker --version
}

# Add current user to docker group
setup_docker_user() {
    if [ -n "$SUDO_USER" ]; then
        print_status "Adding user '$SUDO_USER' to docker group..."
        usermod -aG docker "$SUDO_USER"
        print_warning "Please log out and log back in for group changes to take effect"
    fi
}

# Install Docker Compose (standalone - for older docker versions)
install_docker_compose_standalone() {
    if docker compose version &> /dev/null; then
        print_status "Docker Compose plugin is already installed"
        docker compose version
        return
    fi

    print_status "Installing Docker Compose standalone..."
    COMPOSE_VERSION=$(curl -s https://api.github.com/repos/docker/compose/releases/latest | grep 'tag_name' | cut -d\" -f4)
    curl -L "https://github.com/docker/compose/releases/download/${COMPOSE_VERSION}/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
    chmod +x /usr/local/bin/docker-compose

    print_status "Docker Compose installed: $COMPOSE_VERSION"
}

# Start Portainer
start_portainer() {
    SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

    print_status "Starting Portainer..."
    cd "$SCRIPT_DIR"

    # Use docker compose plugin (v2) or standalone
    if docker compose version &> /dev/null; then
        docker compose up -d
    elif command -v docker-compose &> /dev/null; then
        docker-compose up -d
    else
        print_error "Docker Compose is not installed"
        exit 1
    fi

    print_status "Portainer started successfully!"
}

# Get IP address
get_ip_address() {
    IP=$(hostname -I | awk '{print $1}')
    echo "$IP"
}

# Print access information
print_access_info() {
    IP=$(get_ip_address)
    echo ""
    echo "=========================================="
    echo -e "${GREEN}Portainer Installation Complete!${NC}"
    echo "=========================================="
    echo ""
    echo "Access Portainer at:"
    echo -e "  ${GREEN}HTTPS:${NC} https://${IP}:9443"
    echo -e "  ${YELLOW}HTTP:${NC}  http://${IP}:9000"
    echo ""
    echo "First time setup:"
    echo "  1. Open the URL in your browser"
    echo "  2. Create an admin account"
    echo "  3. Select 'Local' environment"
    echo ""
    echo "Useful commands:"
    echo "  Stop:    docker compose down"
    echo "  Start:   docker compose up -d"
    echo "  Logs:    docker compose logs -f"
    echo "  Status:  docker compose ps"
    echo ""
}

# Main function
main() {
    echo "=========================================="
    echo "Portainer Installation for Ubuntu ARM64"
    echo "=========================================="
    echo ""

    check_root
    check_architecture
    update_system
    install_dependencies
    install_docker
    setup_docker_user
    start_portainer
    print_access_info
}

# Run main function
main "$@"
