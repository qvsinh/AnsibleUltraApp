#!/bin/bash
# Helper script for common CentOS 6 operations using raw module

# Check connectivity
echo "=== Testing connectivity to all CentOS 6 servers ==="
ansible centos6 -m raw -a "echo 'Server is reachable' && hostname"

# Check system info
echo -e "\n=== Checking system information ==="
ansible centos6 -m raw -a "uname -a && cat /etc/redhat-release"

# Check disk space
echo -e "\n=== Checking disk space ==="
ansible centos6 -m raw -a "df -h"

# Check memory
echo -e "\n=== Checking memory ==="
ansible centos6 -m raw -a "free -m"

# Check uptime
echo -e "\n=== Checking uptime ==="
ansible centos6 -m raw -a "uptime"
