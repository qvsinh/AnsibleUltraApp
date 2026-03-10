# Ubuntu Services Installation Guide

## Overview

Two playbooks are available to install services (nginx, PHP, MySQL, vsftpd, supervisor) on Ubuntu 24.04 servers.

## Playbooks

### 1. Native Ansible Playbook (Recommended)

**File:** `playbooks/ubuntu-install-services.yml`

**Advantages:**
- Idempotent (can run multiple times safely)
- Better error handling
- Can skip specific tasks
- Ansible manages state
- Easier to customize per server

**Usage:**
```bash
ansible-playbook playbooks/ubuntu-install-services.yml
```

**With custom variables:**
```bash
ansible-playbook playbooks/ubuntu-install-services.yml -e "php_default_version=8.5"
```

**Check mode (dry run):**
```bash
ansible-playbook playbooks/ubuntu-install-services.yml --check
```

### 2. Script-based Playbook (Quick)

**File:** `playbooks/ubuntu-install-services-script.yml`

**Advantages:**
- Uses your existing script
- Faster to execute
- Familiar script logic

**Disadvantages:**
- Not idempotent
- Less control
- Harder to debug

**Usage:**
```bash
ansible-playbook playbooks/ubuntu-install-services-script.yml
```

## Configuration

### Variables Location

Variables can be configured in multiple places (in order of precedence):

1. **Command line** (highest priority)
   ```bash
   ansible-playbook playbooks/ubuntu-install-services.yml -e "sudo_password=newpass"
   ```

2. **Playbook vars section**
   Edit the `vars:` section in the playbook

3. **Group variables** (recommended)
   File: `group_vars/ultra_ubuntu24.yml`

### Available Variables

```yaml
# System
ubuntu_version: "24.04"
swap_memory: 2048  # Fallback value, auto-calculated based on RAM

# PHP
php_default_version: "8.3"
php_opcache_enable: 0
php_error_reporting: "E_ALL & ~E_DEPRECATED & ~E_STRICT"
php_display_errors: "On"
php_memory_limit: "256M"
php_upload_max_filesize: "1024M"
php_post_max_size: "1024M"
php_max_execution_time: 60
php_max_input_time: 60
php_opcache_interned_strings_buffer: 64
php_opcache_memory_consumption: 128
php_opcache_max_accelerated_files: 65407
php_opcache_revalidate_freq: 300
php_opcache_validate_timestamps: 1

# User
sudo_user: www
sudo_password: sux

# Database
db_username: udbroot
db_password: pdb8wE3q77SA3Utq7nvmp3A
db_password_root: pdb8wE3q77SA3Utq7nvmp3A26
db_username_cli: cli
db_password_cli: pdbJIptj1EFQT5pnjTfHBeF
```

## What Gets Installed

### Services
- **nginx** - Web server
- **MySQL** - Database server
- **vsftpd** - FTP server
- **Supervisor** - Process manager

### PHP Versions
- PHP 7.4 (with FPM)
- PHP 8.1 (with FPM)
- PHP 8.3 (with FPM)
- PHP 8.5 (with FPM)

### PHP Extensions
Each PHP version includes:
- Common, curl, bcmath, mbstring, tokenizer
- MySQL, SQLite3, PostgreSQL
- Redis, Memcached (7.4 only)
- Zip, XML, SOAP, GD, Imagick
- Fileinfo, IMAP, CLI, Opcache
- Intl, Readline, DOM, LDAP (8.1+)

### Additional Tools
- Composer (PHP package manager)
- Certbot (Let's Encrypt SSL)
- Git, wget, curl, zip, unzip
- vim, nano, tmux
- htop, btop, tree
- And many more utilities

## Usage Examples

### Install on all ultra_ubuntu24 servers
```bash
ansible-playbook playbooks/ubuntu-install-services.yml
```

### Install on specific server
```bash
ansible-playbook playbooks/ubuntu-install-services.yml -l ip3001
```

### Install with different PHP version
```bash
ansible-playbook playbooks/ubuntu-install-services.yml -e "php_default_version=8.5"
```

### Install with custom passwords
```bash
ansible-playbook playbooks/ubuntu-install-services.yml \
  -e "sudo_password=MySecurePass123" \
  -e "db_password=MyDBPass456"
```

### Skip MySQL installation
```bash
ansible-playbook playbooks/ubuntu-install-services.yml --skip-tags mysql
```

### Verbose output
```bash
ansible-playbook playbooks/ubuntu-install-services.yml -v
```

### Very verbose (for debugging)
```bash
ansible-playbook playbooks/ubuntu-install-services.yml -vvv
```

## Post-Installation

After installation completes, you'll see:

```
***********************************************************
                    SETUP COMPLETE
***********************************************************

 SSH root user: www/sux
 ----------------
 MySQL udbroot@localhost: pdb8wE3q77SA3Utq7nvmp3A
 MySQL cli@%: pdbJIptj1EFQT5pnjTfHBeF

***********************************************************
          DO NOT LOSE AND KEEP SAFE THIS DATA
***********************************************************
```

### Verify Installation

```bash
# Check services
ansible ultra_ubuntu24 -m shell -a "systemctl status nginx" -b
ansible ultra_ubuntu24 -m shell -a "systemctl status mysql" -b
ansible ultra_ubuntu24 -m shell -a "systemctl status vsftpd" -b

# Check PHP versions
ansible ultra_ubuntu24 -m shell -a "php -v"
ansible ultra_ubuntu24 -m shell -a "php7.4 -v"
ansible ultra_ubuntu24 -m shell -a "php8.1 -v"
ansible ultra_ubuntu24 -m shell -a "php8.3 -v"
ansible ultra_ubuntu24 -m shell -a "php8.5 -v"

# Check MySQL
ansible ultra_ubuntu24 -m shell -a "mysql -u udbroot -ppdb8wE3q77SA3Utq7nvmp3A -e 'SELECT VERSION();'" -b

# Check Composer
ansible ultra_ubuntu24 -m shell -a "composer --version"
```

## Customization

### Edit group variables
```bash
vim group_vars/ultra_ubuntu24.yml
```

### Edit playbook directly
```bash
vim playbooks/ubuntu-install-services.yml
```

### Override for specific server

Create a host_vars file:
```bash
vim host_vars/ip3001.yml
```

Add custom variables:
```yaml
---
php_default_version: "8.5"
php_memory_limit: "512M"
```

## Troubleshooting

### Playbook fails on MySQL secure installation
- This is expected on some systems
- MySQL is still installed and functional
- Manually run: `mysql_secure_installation`

### PHP version not available
- Check if the PPA has the version
- Update `php_default_version` to an available version

### Permission denied errors
- Ensure you're using `-b` or `become: yes`
- Check SSH key has sudo access

### Timeout errors
- Increase async timeout in playbook
- Run on fewer servers at once: `-l server1,server2`

## Scheduled Tasks

The playbook creates these cron jobs:

1. **Certbot renewal** - Daily at 3:10 AM
   - Renews SSL certificates
   - Reloads nginx after renewal

2. **Cache clear** - Daily at 3:20 AM
   - Clears system cache
   - Resets swap

## Security Notes

**Important:** Change default passwords before running in production!

```bash
ansible-playbook playbooks/ubuntu-install-services.yml \
  -e "sudo_password=YOUR_SECURE_PASSWORD" \
  -e "db_password=YOUR_DB_PASSWORD" \
  -e "db_password_cli=YOUR_CLI_PASSWORD"
```

Or update `group_vars/ultra_ubuntu24.yml` with secure passwords.

## Next Steps

After installation:

1. Configure nginx virtual hosts
2. Set up databases
3. Deploy your applications
4. Configure SSL certificates
5. Set up backups
6. Configure firewall rules

## Related Playbooks

- `playbooks/system-update.yml` - Update all packages
- `playbooks/gather-facts.yml` - Gather system information
- `playbooks/user-management.yml` - Manage users
