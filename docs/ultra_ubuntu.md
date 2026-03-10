# Working with Ubuntu Servers

## Configuration

Ubuntu servers have full Ansible support with Python 3 and all modules working correctly.

## Current Setup

- **SSH:** Modern SSH settings
- **Become:** Enabled by default
- **Python:** Uses `/usr/bin/python3`
- **Modules:** All Ansible modules work
- **Features:** Full Ansible functionality (fact caching, etc.)

## Configuration Files

- **Config:** `ansible-ubuntu.cfg`
- **Inventory:** `inventory/ubuntu.ini` or use `ubuntu` group in main inventory
- **Group vars:** `group_vars/ubuntu.yml`

## Common Commands

### Test Connectivity

```bash
# Ping test
ansible ubuntu -m ping

# Gather system facts
ansible ubuntu -m setup
```

### Package Management

```bash
# Install a package
ansible ubuntu -m apt -a "name=vim state=present" -b

# Install multiple packages
ansible ubuntu -m apt -a "name=vim,wget,curl state=present" -b

# Update package cache
ansible ubuntu -m apt -a "update_cache=yes" -b

# Upgrade all packages
ansible ubuntu -m apt -a "update_cache=yes upgrade=dist" -b

# Remove a package
ansible ubuntu -m apt -a "name=package_name state=absent" -b
```

### File Operations

```bash
# Copy a file
ansible ubuntu -m copy -a "src=/local/file dest=/remote/file" -b

# Copy with permissions
ansible ubuntu -m copy -a "src=/local/file dest=/remote/file mode=0644 owner=www-data" -b

# Create a directory
ansible ubuntu -m file -a "path=/path/to/dir state=directory mode=0755" -b

# Delete a file
ansible ubuntu -m file -a "path=/path/to/file state=absent" -b
```

### Service Management

```bash
# Start a service
ansible ubuntu -m service -a "name=nginx state=started" -b

# Stop a service
ansible ubuntu -m service -a "name=nginx state=stopped" -b

# Restart a service
ansible ubuntu -m service -a "name=nginx state=restarted" -b

# Enable service on boot
ansible ubuntu -m service -a "name=nginx enabled=yes" -b
```

### User Management

```bash
# Create a user
ansible ubuntu -m user -a "name=username state=present shell=/bin/bash" -b

# Add user to sudo group
ansible ubuntu -m user -a "name=username groups=sudo append=yes" -b

# Remove a user
ansible ubuntu -m user -a "name=username state=absent remove=yes" -b
```

### Running Commands

```bash
# Run a simple command
ansible ubuntu -m command -a "uptime"

# Run a shell command (with pipes, redirects)
ansible ubuntu -m shell -a "df -h | grep /dev/sda"

# Run with sudo
ansible ubuntu -m command -a "systemctl status nginx" -b
```

### System Information

```bash
# Check disk space
ansible ubuntu -m command -a "df -h"

# Check memory
ansible ubuntu -m command -a "free -m"

# Check OS version
ansible ubuntu -m command -a "lsb_release -a"

# Check uptime
ansible ubuntu -m command -a "uptime"
```

## Running Playbooks

```bash
# Run a playbook on Ubuntu servers only
ansible-playbook -l ubuntu playbooks/system-update.yml

# Run with check mode (dry run)
ansible-playbook -l ubuntu playbooks/system-update.yml --check

# Run with verbose output
ansible-playbook -l ubuntu playbooks/system-update.yml -v
```

## Using Different Configuration Methods

### Method 1: Using ANSIBLE_CONFIG Environment Variable

```bash
# Set config for Ubuntu
export ANSIBLE_CONFIG=./ansible-ubuntu.cfg
ansible all -m ping

# Back to default
export ANSIBLE_CONFIG=./ansible.cfg
```

### Method 2: Using -i Flag (Specify Inventory)

```bash
# Ubuntu servers only
ansible -i inventory/ubuntu.ini all -m ping
```

### Method 3: Using Group Selectors (Recommended)

```bash
# Target Ubuntu servers from main inventory
ansible ubuntu -m ping
```

## Best Practices

### 1. Use Check Mode

Test changes before applying:

```bash
ansible ubuntu -m apt -a "name=nginx state=present" -b --check
```

### 2. Limit Execution

Use `-l` to limit to specific hosts:

```bash
ansible ubuntu -m ping -l ubuntu-server-01
```

### 3. Use Tags in Playbooks

Tag tasks for selective execution:

```yaml
- name: Install packages
  apt:
    name: nginx
    state: present
  tags: packages
```

Run with:

```bash
ansible-playbook playbook.yml --tags packages
```

### 4. Parallel Execution

Adjust forks for faster execution:

```bash
ansible ubuntu -m ping -f 10
```

## Example Playbooks

### System Update Playbook

```yaml
---
- name: Update Ubuntu servers
  hosts: ubuntu
  become: yes
  tasks:
    - name: Update apt cache
      apt:
        update_cache: yes
        cache_valid_time: 3600

    - name: Upgrade all packages
      apt:
        upgrade: dist

    - name: Check if reboot required
      stat:
        path: /var/run/reboot-required
      register: reboot_required

    - name: Display reboot status
      debug:
        msg: "Reboot required: {{ reboot_required.stat.exists }}"
```

### Install Common Packages

```yaml
---
- name: Install common packages
  hosts: ubuntu
  become: yes
  tasks:
    - name: Install packages
      apt:
        name:
          - vim
          - wget
          - curl
          - git
          - htop
          - net-tools
        state: present
        update_cache: yes
```

## Troubleshooting

### Permission denied errors

→ Add `-b` flag for sudo: `ansible ubuntu -m apt -a "..." -b`

### Connection timeout

→ Check SSH connectivity manually: `ssh user@host`

### Module not found

→ Ensure Ansible is properly installed: `ansible --version`

### Fact gathering fails

→ Disable fact gathering: `gather_facts: no` in playbook

## Quick Reference

| Task | Command |
|------|---------|
| Test connectivity | `ansible ubuntu -m ping` |
| Install package | `ansible ubuntu -m apt -a "name=PKG state=present" -b` |
| Update system | `ansible ubuntu -m apt -a "upgrade=dist" -b` |
| Run command | `ansible ubuntu -m command -a "COMMAND"` |
| Copy file | `ansible ubuntu -m copy -a "src=... dest=..." -b` |
| Restart service | `ansible ubuntu -m service -a "name=SVC state=restarted" -b` |
| Run playbook | `ansible-playbook -l ubuntu playbook.yml` |
