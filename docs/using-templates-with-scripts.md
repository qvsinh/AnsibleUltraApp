# Using Ansible Variables in Bash Scripts

## Overview

You can now use variables from `group_vars/ultra_ubuntu24.yml` in your bash installation script by using Jinja2 templates.

## How It Works

### 1. Template File (`.j2`)
**File:** `scripts/ubuntu/ready/1.install-services.sh.j2`

This is a Jinja2 template that contains Ansible variable placeholders:

```bash
#!/bin/bash
UBUNTU_VERSION={{ ubuntu_version }}
SWAP_MEMORY={{ swap_memory }}
PHP_DEFAULT_VERSION={{ php_default_version }}
SUDO_USER={{ sudo_user }}
SUDO_PASSWORD={{ sudo_password }}
DB_USERNAME={{ db_username }}
DB_PASSWORD={{ db_password }}
DB_PASSWORD_ROOT={{ db_password_root }}
# ... and all other variables
```

### 2. Variables File
**File:** `group_vars/ultra_ubuntu24.yml`

Contains all your configuration:

```yaml
ubuntu_version: "24.04"
swap_memory: 2048
php_default_version: "8.3"
sudo_user: www
sudo_password: sux
db_username: udbroot
db_password: pdb8wE3q77SA3Utq7nvmp3A
db_password_root: pdb8wE3q77SA3Utq7nvmp3A26
# ... etc
```

### 3. Playbook Processing
**File:** `playbooks/ubuntu-install-services-script.yml`

The playbook uses the `template` module to:
1. Read the `.j2` template
2. Replace `{{ variable }}` with actual values from `group_vars/ultra_ubuntu24.yml`
3. Generate the final bash script on the remote server
4. Execute it

## Usage

### Run the playbook:
```bash
ansible-playbook playbooks/ubuntu-install-services-script.yml
```

### What happens:
1. Ansible reads `group_vars/ultra_ubuntu24.yml`
2. Processes `scripts/ubuntu/ready/1.install-services.sh.j2`
3. Replaces all `{{ variable }}` with actual values
4. Creates `/home/ubuntu/ansible_script/install-services.sh` with real values
5. Executes the script
6. Cleans up

## Benefits

### ✅ Single Source of Truth
- All configuration in `group_vars/ultra_ubuntu24.yml`
- No need to edit multiple files
- Easy to maintain

### ✅ Per-Server Customization
You can override variables for specific servers:

**Create:** `host_vars/ip3001.yml`
```yaml
---
php_default_version: "8.5"
php_memory_limit: "512M"
sudo_password: "different_password"
```

### ✅ Environment-Specific Settings
Different settings for different groups:

```bash
# Development servers
group_vars/ultra_ubuntu24_dev.yml:
  php_display_errors: "On"
  php_opcache_enable: 0

# Production servers  
group_vars/ultra_ubuntu24_prod.yml:
  php_display_errors: "Off"
  php_opcache_enable: 1
```

### ✅ Command-Line Overrides
```bash
ansible-playbook playbooks/ubuntu-install-services-script.yml \
  -e "php_default_version=8.5" \
  -e "sudo_password=SecurePass123"
```

## File Structure

```
Ansible/
├── group_vars/
│   └── ultra_ubuntu24.yml          # Variables definition
├── scripts/
│   └── ubuntu/
│       └── ready/
│           ├── 1.install-services.sh      # Original (keep for reference)
│           └── 1.install-services.sh.j2   # Template (used by Ansible)
└── playbooks/
    └── ubuntu-install-services-script.yml # Uses template module
```

## Comparison

### Before (Static Script)
```bash
# scripts/ubuntu/ready/1.install-services.sh
SUDO_PASSWORD=sux
DB_PASSWORD=pdb8wE3q77SA3Utq7nvmp3A
```
❌ Hard-coded values  
❌ Must edit script to change  
❌ Same values for all servers

### After (Template)
```bash
# scripts/ubuntu/ready/1.install-services.sh.j2
SUDO_PASSWORD={{ sudo_password }}
DB_PASSWORD={{ db_password }}
```
✅ Variables from group_vars  
✅ Edit one file to change all  
✅ Different values per server/group

## Advanced Examples

### Use Ansible Facts
```bash
# In template
HOSTNAME={{ ansible_hostname }}
IP_ADDRESS={{ ansible_default_ipv4.address }}
TOTAL_RAM={{ ansible_memtotal_mb }}
```

### Conditional Logic
```bash
# In template
{% if ansible_distribution_version == "24.04" %}
UBUNTU_VERSION=24.04
{% else %}
UBUNTU_VERSION=22.04
{% endif %}
```

### Loops
```bash
# In template
{% for user in admin_users %}
useradd {{ user.name }}
{% endfor %}
```

## Troubleshooting

### Template not found
```
Error: Script template not found at scripts/ubuntu/ready/1.install-services.sh.j2
```
**Solution:** Ensure the `.j2` file exists in the correct path

### Variable undefined
```
Error: 'php_default_version' is undefined
```
**Solution:** Add the variable to `group_vars/ultra_ubuntu24.yml`

### Syntax errors in generated script
**Debug:** Add this task before running the script:
```yaml
- name: Display generated script
  command: cat {{ remote_script_path }}
  register: script_content

- debug:
    var: script_content.stdout_lines
```

## Best Practices

1. **Keep original script**: Maintain `1.install-services.sh` as reference
2. **Use template**: Run playbook with `1.install-services.sh.j2`
3. **Version control**: Commit both `.sh` and `.j2` files
4. **Test changes**: Use `--check` mode first
5. **Secure passwords**: Use Ansible Vault for sensitive data

## Security with Ansible Vault

Encrypt sensitive variables:

```bash
# Encrypt the group_vars file
ansible-vault encrypt group_vars/ultra_ubuntu24.yml

# Run playbook with vault password
ansible-playbook playbooks/ubuntu-install-services-script.yml --ask-vault-pass

# Or use password file
ansible-playbook playbooks/ubuntu-install-services-script.yml --vault-password-file ~/.vault_pass
```

## Next Steps

1. ✅ Created template: `1.install-services.sh.j2`
2. ✅ Updated playbook to use template module
3. ✅ Variables automatically loaded from `group_vars/ultra_ubuntu24.yml`
4. 🎯 Run: `ansible-playbook playbooks/ubuntu-install-services-script.yml`

Now your bash script uses Ansible variables! 🚀
