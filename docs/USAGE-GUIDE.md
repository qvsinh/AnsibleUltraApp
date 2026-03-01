# Ansible Usage Guide - Multiple Configurations

## Configuration Files

You now have **3 different Ansible configurations**:

### 1. **Main Configuration** (Default)
- **File:** `ansible.cfg`
- **Inventory:** `inventory/hosts.ini`
- **Includes:** All servers (CentOS 6, CentOS 7, Ubuntu)
- **Use when:** Managing all servers together

### 2. **CentOS 6 Only Configuration**
- **File:** `ansible-centos6.cfg`
- **Inventory:** `inventory/centos6.ini`
- **Includes:** Only CentOS 6 servers (249 servers)
- **Use when:** Working exclusively with CentOS 6 servers

### 3. **Ubuntu Only Configuration**
- **File:** `ansible-ubuntu.cfg`
- **Inventory:** `inventory/ubuntu.ini`
- **Includes:** Only Ubuntu servers
- **Use when:** Working exclusively with Ubuntu servers

## How to Use Different Configurations

### Method 1: Using ANSIBLE_CONFIG Environment Variable

```bash
# For CentOS 6 servers
export ANSIBLE_CONFIG=./ansible-centos6.cfg
ansible all -m raw -a "hostname"

# For Ubuntu servers
export ANSIBLE_CONFIG=./ansible-ubuntu.cfg
ansible all -m ping

# Back to default
export ANSIBLE_CONFIG=./ansible.cfg
```

### Method 2: Using -i Flag (Specify Inventory)

```bash
# CentOS 6 servers only
ansible -i inventory/centos6.ini all -m raw -a "hostname"

# Ubuntu servers only
ansible -i inventory/ubuntu.ini all -m ping

# All servers (default)
ansible all -m raw -a "hostname"
```

### Method 3: Using Group Selectors (Recommended)

```bash
# Target CentOS 6 servers from main inventory
ansible centos6 -m raw -a "hostname"

# Target Ubuntu servers from main inventory
ansible ubuntu -m ping

# Target all CentOS (6 and 7)
ansible centos -m raw -a "hostname"
```

## Key Differences Between Configurations

### CentOS 6 Configuration (`ansible-centos6.cfg`)
- **SSH:** Legacy ssh-rsa support enabled
- **Become:** Disabled by default (use `-b` when needed)
- **Python:** Uses `/usr/bin/python3` (Python 3.6.6)
- **Modules:** Use `raw` module for most operations
- **Logs:** Separate log file `logs/ansible-centos6.log`

### Ubuntu Configuration (`ansible-ubuntu.cfg`)
- **SSH:** Modern SSH settings
- **Become:** Enabled by default
- **Python:** Uses `/usr/bin/python3`
- **Modules:** All Ansible modules work
- **Features:** Full Ansible functionality (fact caching, etc.)
- **Logs:** Separate log file `logs/ansible-ubuntu.log`

## Common Commands by OS

### CentOS 6 Commands (Use raw module)

```bash
# Check connectivity
ansible centos6 -m raw -a "echo 'OK' && hostname"

# System info
ansible centos6 -m raw -a "cat /etc/redhat-release && uname -r"

# Disk space
ansible centos6 -m raw -a "df -h"

# Memory
ansible centos6 -m raw -a "free -m"

# Install packages
ansible centos6 -m raw -a "sudo yum install -y vim wget curl"

# Update all packages
ansible centos6 -m raw -a "sudo yum update -y"

# Check specific service
ansible centos6 -m raw -a "sudo service httpd status"

# Run custom script
ansible centos6 -m raw -a "bash /path/to/script.sh"
```

### Ubuntu Commands (Full Ansible modules)

```bash
# Ping test
ansible ubuntu -m ping

# Gather facts
ansible ubuntu -m setup

# Install packages
ansible ubuntu -m apt -a "name=vim state=present" -b

# Update packages
ansible ubuntu -m apt -a "update_cache=yes upgrade=dist" -b

# Copy files
ansible ubuntu -m copy -a "src=/local/file dest=/remote/file" -b

# Run playbooks
ansible-playbook -l ubuntu playbooks/system-update.yml
```

## Best Practices

### 1. **Use Group Variables**
The current setup already uses group variables effectively:
- `group_vars/centos6.yml` - CentOS 6 specific settings
- `group_vars/ubuntu.yml` - Ubuntu specific settings

### 2. **Limit Execution**
Always use `-l` or group names to target specific servers:

```bash
# Good - specific targeting
ansible centos6 -m raw -a "uptime"
ansible ubuntu -m ping

# Avoid - might fail on mixed environments
ansible all -m ping  # Will fail on CentOS 6
```

### 3. **Use Check Mode**
Test changes before applying:

```bash
ansible ubuntu -m apt -a "name=nginx state=present" -b --check
```

### 4. **Parallel Execution**
Adjust forks for large-scale operations:

```bash
# Run on 50 servers at once
ansible centos6 -m raw -a "uptime" -f 50
```

## Quick Reference

| Task | CentOS 6 | Ubuntu |
|------|----------|--------|
| Test connectivity | `ansible centos6 -m raw -a "echo OK"` | `ansible ubuntu -m ping` |
| Install package | `ansible centos6 -m raw -a "sudo yum install -y PKG"` | `ansible ubuntu -m apt -a "name=PKG state=present" -b` |
| Run command | `ansible centos6 -m raw -a "COMMAND"` | `ansible ubuntu -m command -a "COMMAND"` |
| Copy file | `ansible centos6 -m raw -a "scp ..."` | `ansible ubuntu -m copy -a "src=... dest=..."` |
| Update system | `ansible centos6 -m raw -a "sudo yum update -y"` | `ansible ubuntu -m apt -a "upgrade=dist" -b` |

## Helper Scripts

Run the helper script for common CentOS 6 operations:

```bash
./scripts/centos6-commands.sh
```

## Troubleshooting

### CentOS 6: "Module failed" errors
→ Use `raw` module instead of regular modules

### SSH key errors
→ Legacy ssh-rsa support is configured in `ansible.cfg` and `ansible-centos6.cfg`

### Python version errors
→ CentOS 6 has Python 3.6.6, which is too old for modern Ansible modules. Use `raw` module.

### Permission denied
→ Add `-b` flag for sudo: `ansible ubuntu -m apt -a "..." -b`
