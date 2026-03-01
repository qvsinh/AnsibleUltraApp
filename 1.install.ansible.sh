#!/bin/bash

set -e

echo "=========================================="
echo "Ansible Installation Script for Linux Mint 22"
echo "=========================================="
echo ""

check_root() {
    if [[ $EUID -eq 0 ]]; then
        echo "ERROR: Do not run this script as root"
        exit 1
    fi
}

install_ansible() {
    echo "[1/4] Updating package lists..."
    sudo apt update

    echo "[2/4] Installing software-properties-common..."
    sudo apt install -y software-properties-common

    echo "[3/4] Adding Ansible PPA..."
    sudo add-apt-repository --yes ppa:ansible/ansible
    sudo apt update

    echo "[4/4] Installing Ansible..."
    sudo apt install -y ansible

    echo ""
    echo "Ansible installation completed!"
    ansible --version
}

install_additional_tools() {
    echo ""
    echo "Installing additional useful tools..."
    sudo apt install -y \
        sshpass \
        python3-pip \
        git \
        vim

    echo "Installing Python libraries for Ansible..."
    pip3 install --user \
        jinja2 \
        netaddr \
        paramiko
}

setup_ssh_config() {
    echo ""
    echo "Setting up SSH configuration..."
    
    if [ ! -d ~/.ssh ]; then
        mkdir -p ~/.ssh
        chmod 700 ~/.ssh
    fi

    if [ ! -f ~/.ssh/id_rsa ]; then
        echo "No SSH key found. Generate one with:"
        echo "  ssh-keygen -t rsa -b 4096 -C 'ansible@$(hostname)'"
    else
        echo "SSH key already exists at ~/.ssh/id_rsa"
    fi
}

main() {
    check_root
    install_ansible
    install_additional_tools
    setup_ssh_config

    echo ""
    echo "=========================================="
    echo "Installation Complete!"
    echo "=========================================="
    echo ""
    echo "Next steps:"
    echo "1. Configure your inventory in inventory/ directory"
    echo "2. Set up SSH keys for passwordless authentication"
    echo "3. Test connectivity: ansible all -m ping"
    echo ""
}

main
