# How to Verify Template Generation

This guide shows you how to generate a bash script from the Jinja2 template with variables from `group_vars/ultra_ubuntu24.yml` for verification before deploying.

## Quick Start

### Method 1: Using the Verification Playbook (Easiest)

```bash
cd /home/sin/workx/Ansible

# Generate the script locally
ansible-playbook playbooks/generate-script-locally.yml

# View the generated script
cat scripts/ubuntu/ready/1.install-services-generated.sh

# Or edit it
vim scripts/ubuntu/ready/1.install-services-generated.sh
```

**Output:** `scripts/ubuntu/ready/1.install-services-generated.sh` with all variables replaced

### Method 2: Using the Verification Script

```bash
cd /home/sin/workx/Ansible

# Run the verification script
./scripts/verify-template.sh
```

This will:
- Generate the script
- Show preview of first 50 lines
- Display helpful commands to inspect the output

## Detailed Methods

### Method 3: Manual Template Rendering with Ansible

```bash
# Generate for specific host
ansible localhost -m template \
  -a "src=scripts/ubuntu/ready/1.install-services.sh.j2 dest=/tmp/verify-script.sh" \
  -e @group_vars/ultra_ubuntu24.yml

# View the result
cat /tmp/verify-script.sh
```

### Method 4: Using Python with Jinja2

Create a quick Python script:

```python
#!/usr/bin/env python3
import yaml
from jinja2 import Template

# Load variables
with open('group_vars/ultra_ubuntu24.yml', 'r') as f:
    vars = yaml.safe_load(f)

# Load template
with open('scripts/ubuntu/ready/1.install-services.sh.j2', 'r') as f:
    template = Template(f.read())

# Render
output = template.render(vars)

# Save
with open('scripts/ubuntu/ready/1.install-services-generated.sh', 'w') as f:
    f.write(output)

print("✅ Generated: scripts/ubuntu/ready/1.install-services-generated.sh")
```

## What to Verify

After generating the script, check these important values:

### 1. Check Configuration Variables

```bash
# Check all configuration at the top
head -n 30 scripts/ubuntu/ready/1.install-services-generated.sh

# Should show:
# UBUNTU_VERSION=24.04
# SWAP_MEMORY=2048
# PHP_DEFAULT_VERSION=8.3
# SUDO_USER=www
# SUDO_PASSWORD=sux
# DB_USERNAME=udbroot
# DB_PASSWORD=pdb8wE3q77SA3Utq7nvmp3A
# etc...
```

### 2. Check Sensitive Data

```bash
# Verify passwords are correct
grep -E "PASSWORD|DB_" scripts/ubuntu/ready/1.install-services-generated.sh | head -n 10
```

### 3. Check PHP Configuration

```bash
# Check PHP settings
grep "PHP_" scripts/ubuntu/ready/1.install-services-generated.sh | head -n 20
```

### 4. Verify No Template Syntax Remains

```bash
# Should return nothing - all {{ }} should be replaced
grep "{{" scripts/ubuntu/ready/1.install-services-generated.sh
grep "}}" scripts/ubuntu/ready/1.install-services-generated.sh

# If you see {{ }} in output, variables are missing!
```

### 5. Compare with Original

```bash
# Compare template vs generated
diff -u scripts/ubuntu/ready/1.install-services.sh.j2 \
        scripts/ubuntu/ready/1.install-services-generated.sh | head -n 50
```

## Verification Checklist

- [ ] All `{{ variable }}` placeholders are replaced
- [ ] Passwords are correct and not showing `{{ }}`
- [ ] PHP version matches your requirements
- [ ] Database credentials are correct
- [ ] User/password for sudo are correct
- [ ] No syntax errors (run `bash -n script.sh`)
- [ ] File permissions look correct

## Test Syntax

Before deploying, verify bash syntax:

```bash
# Check for syntax errors
bash -n scripts/ubuntu/ready/1.install-services-generated.sh

# If no output, syntax is OK
# If errors, they will be displayed
```

## Override Variables for Testing

Generate with different values:

```bash
# Generate with custom variables
ansible-playbook playbooks/generate-script-locally.yml \
  -e "php_default_version=8.5" \
  -e "sudo_password=TestPassword123"

# Check the generated file
grep "PHP_DEFAULT_VERSION=" scripts/ubuntu/ready/1.install-services-generated.sh
grep "SUDO_PASSWORD=" scripts/ubuntu/ready/1.install-services-generated.sh
```

## Generate for Specific Host

If you have host-specific variables:

```bash
# Generate for specific host (uses host_vars if exists)
ansible-playbook playbooks/generate-script-locally.yml \
  -e "target_host=ip3001"
```

## Common Issues

### Issue 1: Variable Not Replaced

**Problem:**
```bash
SUDO_PASSWORD={{ sudo_password }}  # Still has {{ }}
```

**Solution:**
- Check variable exists in `group_vars/ultra_ubuntu24.yml`
- Check spelling matches exactly
- Reload playbook

### Issue 2: Empty Values

**Problem:**
```bash
SUDO_PASSWORD=
```

**Solution:**
- Variable is defined but empty in group_vars
- Add value to `group_vars/ultra_ubuntu24.yml`

### Issue 3: Wrong Values

**Problem:**
```bash
SUDO_PASSWORD=wrong_value
```

**Solution:**
- Check which vars file is being loaded
- Verify no host_vars override
- Check for typos in group_vars

## Inspect Specific Sections

### Check MySQL Setup

```bash
# View MySQL configuration section
sed -n '/MySQL setup/,/vsftpd/p' scripts/ubuntu/ready/1.install-services-generated.sh
```

### Check PHP 8.3 Configuration

```bash
# View PHP 8.3 section
sed -n '/php8.3 setup/,/php8.5 setup/p' scripts/ubuntu/ready/1.install-services-generated.sh
```

### Check Swap Configuration

```bash
# View swap setup
sed -n '/SWAP Memory setup/,/Custom CLI/p' scripts/ubuntu/ready/1.install-services-generated.sh
```

## Advanced: Generate with Ansible Facts

To include system facts (like hostname, IP):

```bash
# Generate with facts from a real host
ansible ip3001 -m template \
  -a "src=scripts/ubuntu/ready/1.install-services.sh.j2 dest=/tmp/verify.sh" \
  --become

# Copy back to local
ansible ip3001 -m fetch \
  -a "src=/tmp/verify.sh dest=./scripts/ubuntu/ready/1.install-services-generated.sh flat=yes"
```

## Clean Up

After verification:

```bash
# Remove generated file
rm scripts/ubuntu/ready/1.install-services-generated.sh

# Or keep it for reference
mv scripts/ubuntu/ready/1.install-services-generated.sh \
   scripts/ubuntu/ready/1.install-services-generated-$(date +%Y%m%d).sh
```

## Integration with Git

Add to `.gitignore`:

```bash
# Add to .gitignore
echo "scripts/ubuntu/ready/*-generated.sh" >> .gitignore
echo "scripts/ubuntu/ready/*-generated-*.sh" >> .gitignore
```

This prevents accidentally committing generated scripts with passwords.

## Quick Commands Reference

```bash
# Generate
ansible-playbook playbooks/generate-script-locally.yml

# View
cat scripts/ubuntu/ready/1.install-services-generated.sh

# Check syntax
bash -n scripts/ubuntu/ready/1.install-services-generated.sh

# Search for passwords
grep PASSWORD scripts/ubuntu/ready/1.install-services-generated.sh

# Verify no templates remain
grep "{{" scripts/ubuntu/ready/1.install-services-generated.sh

# Compare with template
diff scripts/ubuntu/ready/1.install-services.sh.j2 \
     scripts/ubuntu/ready/1.install-services-generated.sh | less
```

## Summary

1. **Generate:** `ansible-playbook playbooks/generate-script-locally.yml`
2. **Verify:** Check passwords, variables, syntax
3. **Test:** `bash -n generated-script.sh`
4. **Deploy:** Run the main playbook when satisfied

The generated script is exactly what will run on your remote servers! 🎯
