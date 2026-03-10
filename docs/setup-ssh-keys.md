# SSH Keys Setup Playbook

This playbook allows you to deploy SSH public keys to one or multiple users across your servers.

## Features

- ✅ Deploy SSH keys to single or multiple users
- ✅ Support multiple keys per user
- ✅ Optionally create users if they don't exist
- ✅ Proper permissions (0700 for .ssh, 0600 for authorized_keys)
- ✅ Non-destructive (adds keys without removing existing ones)
- ✅ Flexible configuration via variables or command line

## Quick Start

### Method 1: Using Variables File

1. **Edit the SSH keys configuration:**

```bash
vim group_vars/ssh_keys.yml
```

2. **Add your users and SSH keys:**

```yaml
ssh_users:
  - username: ubuntu
    ssh_keys:
      - "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABAQC... your-key-here"
  
  - username: www
    ssh_keys:
      - "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABAQC... your-key-here"
```

3. **Run the playbook:**

```bash
ansible-playbook playbooks/setup-ssh-keys.yml -e @group_vars/ssh_keys.yml
```

### Method 2: Command Line (Single User)

```bash
ansible-playbook playbooks/setup-ssh-keys.yml \
  -e "ssh_users=[{'username': 'ubuntu', 'ssh_keys': ['ssh-rsa AAAAB3...']}]"
```

### Method 3: Command Line (Multiple Users)

```bash
ansible-playbook playbooks/setup-ssh-keys.yml \
  -e "ssh_users=[
    {'username': 'ubuntu', 'ssh_keys': ['ssh-rsa AAAAB3...']},
    {'username': 'www', 'ssh_keys': ['ssh-rsa AAAAB3...']}
  ]"
```

## Usage Examples

### Example 1: Deploy Keys to Specific Hosts

```bash
# Deploy to ultra_ubuntu24 group
ansible-playbook playbooks/setup-ssh-keys.yml \
  -e @group_vars/ssh_keys.yml \
  -e "target_hosts=ultra_ubuntu24"

# Deploy to specific host
ansible-playbook playbooks/setup-ssh-keys.yml \
  -e @group_vars/ssh_keys.yml \
  -e "target_hosts=ultra1"
```

### Example 2: Create Users if Missing

```bash
ansible-playbook playbooks/setup-ssh-keys.yml \
  -e @group_vars/ssh_keys.yml \
  -e "create_users_if_missing=true"
```

### Example 3: Add Multiple Keys for One User

Edit `group_vars/ssh_keys.yml`:

```yaml
ssh_users:
  - username: ubuntu
    ssh_keys:
      - "ssh-rsa AAAAB3... laptop-key"
      - "ssh-rsa AAAAB3... desktop-key"
      - "ssh-rsa AAAAB3... ci-cd-key"
```

### Example 4: Deploy to Multiple Groups

```bash
ansible-playbook playbooks/setup-ssh-keys.yml \
  -e @group_vars/ssh_keys.yml \
  -e "target_hosts=ultra_ubuntu24:t369"
```

## Configuration Variables

### Required Variables

| Variable | Type | Description | Example |
|----------|------|-------------|---------|
| `ssh_users` | list | Array of users with their SSH keys | See below |

### Optional Variables

| Variable | Type | Default | Description |
|----------|------|---------|-------------|
| `target_hosts` | string | `all` | Target hosts or groups |
| `create_users_if_missing` | boolean | `false` | Create users if they don't exist |
| `default_shell` | string | `/bin/bash` | Default shell for new users |

### SSH Users Structure

```yaml
ssh_users:
  - username: "user1"           # Required: username
    ssh_keys:                   # Required: list of SSH public keys
      - "ssh-rsa AAAAB3..."
      - "ssh-ed25519 AAAAC3..."
  
  - username: "user2"
    ssh_keys:
      - "ssh-rsa AAAAB3..."
```

## Getting Your SSH Public Key

### From Your Local Machine

```bash
# Display your default SSH public key
cat ~/.ssh/id_rsa.pub

# Or if you use ed25519
cat ~/.ssh/id_ed25519.pub

# Generate a new key if you don't have one
ssh-keygen -t rsa -b 4096 -C "your_email@example.com"
```

### Copy Key to Clipboard

```bash
# Linux
cat ~/.ssh/id_rsa.pub | xclip -selection clipboard

# macOS
cat ~/.ssh/id_rsa.pub | pbcopy

# Windows (Git Bash)
cat ~/.ssh/id_rsa.pub | clip
```

## Advanced Usage

### Host-Specific SSH Keys

Create host-specific variable files:

**`host_vars/ultra1.yml`:**
```yaml
ssh_users:
  - username: ubuntu
    ssh_keys:
      - "ssh-rsa AAAAB3... ultra1-specific-key"
```

**`host_vars/ultra2.yml`:**
```yaml
ssh_users:
  - username: ubuntu
    ssh_keys:
      - "ssh-rsa AAAAB3... ultra2-specific-key"
```

### Group-Specific SSH Keys

**`group_vars/ultra_ubuntu24.yml`:**
```yaml
ssh_users:
  - username: ubuntu
    ssh_keys:
      - "ssh-rsa AAAAB3... ubuntu24-group-key"
  - username: www
    ssh_keys:
      - "ssh-rsa AAAAB3... www-key"
```

### Combine with Installation Playbook

Run SSH key setup before service installation:

```bash
# Setup SSH keys first
ansible-playbook playbooks/setup-ssh-keys.yml \
  -e @group_vars/ssh_keys.yml \
  -e "target_hosts=ultra_ubuntu24"

# Then install services
ansible-playbook playbooks/ubuntu-install-services-script.yml
```

## Security Best Practices

### 1. Use Strong Keys

```bash
# Generate ED25519 key (recommended)
ssh-keygen -t ed25519 -C "your_email@example.com"

# Or RSA 4096-bit
ssh-keygen -t rsa -b 4096 -C "your_email@example.com"
```

### 2. Protect Your Private Keys

```bash
# Set correct permissions on private key
chmod 600 ~/.ssh/id_rsa
chmod 600 ~/.ssh/id_ed25519
```

### 3. Use Different Keys for Different Purposes

- Personal laptop: `id_rsa_personal`
- Work laptop: `id_rsa_work`
- CI/CD: `id_rsa_cicd`
- Emergency access: `id_rsa_emergency`

### 4. Encrypt Sensitive Data with Ansible Vault

```bash
# Encrypt the SSH keys file
ansible-vault encrypt group_vars/ssh_keys.yml

# Run playbook with vault password
ansible-playbook playbooks/setup-ssh-keys.yml \
  -e @group_vars/ssh_keys.yml \
  --ask-vault-pass
```

## Verification

### Check SSH Key Installation

```bash
# Verify keys are installed
ansible ultra_ubuntu24 -m shell \
  -a "cat /home/ubuntu/.ssh/authorized_keys"

# Test SSH connection
ssh ubuntu@52.198.167.6
```

### Check Permissions

```bash
ansible ultra_ubuntu24 -m shell \
  -a "ls -la /home/ubuntu/.ssh/"

# Should show:
# drwx------ .ssh (0700)
# -rw------- authorized_keys (0600)
```

## Troubleshooting

### Issue 1: Permission Denied After Adding Key

**Problem:** Still getting "Permission denied (publickey)"

**Solutions:**
```bash
# Check SSH key permissions on local machine
chmod 600 ~/.ssh/id_rsa

# Verify key is loaded in SSH agent
ssh-add -l

# Add key to agent if needed
ssh-add ~/.ssh/id_rsa

# Test with verbose output
ssh -vvv ubuntu@52.198.167.6
```

### Issue 2: User Doesn't Exist

**Problem:** `User www does not exist`

**Solution:**
```bash
# Run with create_users_if_missing=true
ansible-playbook playbooks/setup-ssh-keys.yml \
  -e @group_vars/ssh_keys.yml \
  -e "create_users_if_missing=true"
```

### Issue 3: Wrong Key Format

**Problem:** `Invalid key format`

**Solution:**
- Ensure you're copying the PUBLIC key (ends with .pub)
- Key should start with `ssh-rsa`, `ssh-ed25519`, or `ecdsa-sha2-nistp256`
- No line breaks in the key string
- Include the entire key including the comment at the end

### Issue 4: Multiple Keys Not Working

**Problem:** Only one key works

**Solution:**
```yaml
# Ensure keys are in a list format
ssh_users:
  - username: ubuntu
    ssh_keys:
      - "ssh-rsa AAAAB3... key1"
      - "ssh-rsa AAAAB3... key2"  # Each key on new line with dash
```

## Integration Examples

### Example 1: Setup SSH Keys During Server Provisioning

```bash
# 1. Setup SSH keys
ansible-playbook playbooks/setup-ssh-keys.yml \
  -e @group_vars/ssh_keys.yml \
  -e "target_hosts=ultra1" \
  -e "create_users_if_missing=true"

# 2. Install services
ansible-playbook playbooks/ubuntu-install-services-script.yml
```

### Example 2: Rotate SSH Keys

```bash
# Update keys in group_vars/ssh_keys.yml
vim group_vars/ssh_keys.yml

# Deploy new keys (keeps old keys)
ansible-playbook playbooks/setup-ssh-keys.yml \
  -e @group_vars/ssh_keys.yml

# To replace all keys (exclusive mode), modify playbook:
# Change: exclusive: no
# To: exclusive: yes
```

### Example 3: Emergency Access Setup

```yaml
# group_vars/emergency_access.yml
ssh_users:
  - username: ubuntu
    ssh_keys:
      - "ssh-rsa AAAAB3... emergency-access-key"
  - username: root
    ssh_keys:
      - "ssh-rsa AAAAB3... emergency-root-key"
```

```bash
ansible-playbook playbooks/setup-ssh-keys.yml \
  -e @group_vars/emergency_access.yml \
  -e "target_hosts=all"
```

## File Structure

```
Ansible/
├── playbooks/
│   └── setup-ssh-keys.yml          # Main playbook
├── group_vars/
│   ├── ssh_keys.yml                # SSH keys configuration
│   ├── ultra_ubuntu24.yml          # Group-specific keys (optional)
│   └── emergency_access.yml        # Emergency keys (optional)
├── host_vars/
│   ├── ultra1.yml                  # Host-specific keys (optional)
│   └── ultra2.yml                  # Host-specific keys (optional)
└── docs/
    └── setup-ssh-keys.md           # This documentation
```

## Quick Reference Commands

```bash
# Basic usage
ansible-playbook playbooks/setup-ssh-keys.yml -e @group_vars/ssh_keys.yml

# Specific hosts
ansible-playbook playbooks/setup-ssh-keys.yml -e @group_vars/ssh_keys.yml -e "target_hosts=ultra1"

# Create users if missing
ansible-playbook playbooks/setup-ssh-keys.yml -e @group_vars/ssh_keys.yml -e "create_users_if_missing=true"

# With vault encryption
ansible-playbook playbooks/setup-ssh-keys.yml -e @group_vars/ssh_keys.yml --ask-vault-pass

# Dry run (check mode)
ansible-playbook playbooks/setup-ssh-keys.yml -e @group_vars/ssh_keys.yml --check

# Verbose output
ansible-playbook playbooks/setup-ssh-keys.yml -e @group_vars/ssh_keys.yml -vv
```

## Summary

This playbook provides a flexible and secure way to manage SSH keys across your infrastructure. It supports:

- ✅ Single or multiple users
- ✅ Single or multiple keys per user
- ✅ Host/group-specific configurations
- ✅ User creation if needed
- ✅ Proper security permissions
- ✅ Non-destructive key addition

Perfect for initial server setup, key rotation, or emergency access management! 🔑
