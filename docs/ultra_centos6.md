# Working with CentOS 6 Servers (Python 3.6.6)

## Issue

Your CentOS 6 servers have Python 3.6.6, but Ansible 2.20.3 requires Python 3.8+ on managed nodes.

## Solutions

### Option 1: Use Raw Module (No Python Required)

The `raw` module executes commands directly via SSH without requiring Python:

```bash
# Execute commands on all CentOS 6 servers
ansible centos6 -m raw -a "uptime"
ansible centos6 -m raw -a "df -h"
ansible centos6 -m raw -a "free -m"

# Run commands with sudo
ansible centos6 -m raw -a "sudo yum update -y"
```

### Option 2: Install Python 3.8+ from Source

You need to compile Python 3.8+ on the CentOS 6 servers:

```bash
# Use raw module to install Python 3.8
ansible centos6 -m raw -a "sudo yum install -y gcc openssl-devel bzip2-devel libffi-devel wget make"
ansible centos6 -m raw -a "cd /tmp && wget https://www.python.org/ftp/python/3.8.18/Python-3.8.18.tgz"
ansible centos6 -m raw -a "cd /tmp && tar xzf Python-3.8.18.tgz"
ansible centos6 -m raw -a "cd /tmp/Python-3.8.18 && sudo ./configure --enable-optimizations && sudo make altinstall"
```

Then update inventory to use `/usr/local/bin/python3.8`

### Option 3: Downgrade Ansible (Not Recommended)

Install Ansible 2.16 which supports Python 3.6, but this is complex on Ubuntu 24.04.

## Current Configuration

- **SSH Key Algorithm:** Configured to support legacy ssh-rsa
- **Python Interpreter:** Set to `/usr/bin/python3` (Python 3.6.6)
- **Become:** Disabled by default (use `-b` flag when needed)

## Recommended Commands

### Check server status

```bash
ansible centos6 -m raw -a "hostname && uptime"
```

### Update packages

```bash
ansible centos6 -m raw -a "sudo yum update -y"
```

### Check disk space

```bash
ansible centos6 -m raw -a "df -h"
```

### Install packages

```bash
ansible centos6 -m raw -a "sudo yum install -y vim wget curl"
```

### Execute scripts

```bash
ansible centos6 -m raw -a "sudo bash -c 'your-command-here'"
```

## Limitations

With Python 3.6.6, these Ansible modules **will NOT work**:

- `ping` module (use `raw` with `echo` instead)
- `copy` module (use `raw` with `scp` or `rsync`)
- `template` module
- Most other modules

## Alternative: Use Ansible for CentOS 7/Ubuntu Only

Consider managing CentOS 6 servers separately with shell scripts or raw commands, and use full Ansible features for CentOS 7 and Ubuntu servers which have compatible Python versions.

## Example Commands

```bash
# Test connectivity (works!)
ansible ip1 -m raw -a "echo 'Connection successful' && hostname && uptime"

# Check all 249 CentOS 6 servers
ansible centos6 -m raw -a "hostname && uptime"

# Check disk space
ansible centos6 -m raw -a "df -h"

# Update packages (with sudo)
ansible centos6 -m raw -a "sudo yum update -y"

# Install packages
ansible centos6 -m raw -a "sudo yum install -y vim wget curl"

# Run helper script
./scripts/centos6-commands.sh
```

## Configuration Files

- **Config:** `ansible-centos6.cfg`
- **Inventory:** `inventory/centos6.ini` or use `centos6` group in main inventory
- **Group vars:** `group_vars/centos6.yml`
- **Helper script:** `scripts/centos6-commands.sh`

## Troubleshooting

### "Module failed" errors

→ Use `raw` module instead of regular modules

### SSH key errors

→ Legacy ssh-rsa support is configured in `ansible.cfg` and `ansible-centos6.cfg`

### Python version errors

→ CentOS 6 has Python 3.6.6, which is too old for modern Ansible modules. Use `raw` module.

### Permission denied

→ Add `-b` flag for sudo when needed
