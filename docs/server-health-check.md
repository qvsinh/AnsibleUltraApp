# Server Health Check Scripts

## Overview

Two scripts are available to check which CentOS 6 servers are alive or dead, and automatically separate them into different inventory files.

## Scripts

### 1. Ping-based Check (Faster)

**Script:** `scripts/check-centos6-servers.sh`

**Method:** Uses ICMP ping to check network connectivity

**Advantages:**
- Very fast (5 second timeout per server)
- Runs 20 parallel checks
- No authentication required
- Quick network-level check

**Disadvantages:**
- Only tests network connectivity
- Doesn't verify SSH access
- Some servers may block ICMP

**Usage:**
```bash
./scripts/check-centos6-servers.sh
```

### 2. Ansible-based Check (More Accurate)

**Script:** `scripts/check-centos6-ansible.sh`

**Method:** Uses Ansible's `raw` module to test SSH connectivity

**Advantages:**
- Tests actual SSH access
- Uses configured SSH keys
- Verifies servers are actually manageable
- More reliable for Ansible operations

**Disadvantages:**
- Slower than ping
- Requires SSH authentication
- May timeout on slow connections

**Usage:**
```bash
./scripts/check-centos6-ansible.sh
```

## Output Files

Both scripts generate two inventory files:

### Live Servers
**File:** `inventory/hosts.centos6.live.ini`

Contains all servers that responded successfully:
```ini
# Live CentOS 6 Servers
# Generated: Sun Mar 2 18:09:00 UTC 2026
# Total: 200 servers

[ultra_centos6]
ip1 ansible_host=153.126.132.44
ip2 ansible_host=160.16.201.22
...
```

### Dead Servers
**File:** `inventory/hosts.centos6.die.ini`

Contains all servers that failed to respond:
```ini
# Dead/Unreachable CentOS 6 Servers
# Generated: Sun Mar 2 18:09:00 UTC 2026
# Total: 49 servers

[ultra_centos6]
ip50 ansible_host=160.16.222.245
ip75 ansible_host=49.212.60.84
...
```

## Using the Generated Inventories

### Work with only live servers
```bash
# Use live servers inventory
ansible -i inventory/hosts.centos6.live.ini ultra_centos6 -m raw -a "uptime"

# Or set in environment
export ANSIBLE_CONFIG=./ansible.cfg
ansible -i inventory/hosts.centos6.live.ini all -m raw -a "df -h"
```

### Investigate dead servers
```bash
# Check dead servers manually
ansible -i inventory/hosts.centos6.die.ini ultra_centos6 -m raw -a "echo test" -vvv
```

### Re-check dead servers later
```bash
# Create a script to only check previously dead servers
ansible -i inventory/hosts.centos6.die.ini ultra_centos6 -m raw -a "hostname"
```

## Example Output

```
==========================================
CentOS 6 Server Availability Check
==========================================

Found 249 servers to check

Checking servers (timeout: 5s, parallel: 20)...

✓ ip1 (153.126.132.44) - ALIVE
✗ ip2 (160.16.201.22) - DEAD
✓ ip3 (153.126.157.9) - ALIVE
✓ ip4 (160.16.199.170) - ALIVE
...

==========================================
Results Summary
==========================================
Live servers: 200
Dead servers: 49
Total checked: 249

==========================================
Files Created
==========================================
✓ inventory/hosts.centos6.live.ini (200 servers)
✓ inventory/hosts.centos6.die.ini (49 servers)

Availability: 80%

Done!
```

## Scheduling Regular Checks

You can schedule regular health checks using cron:

```bash
# Edit crontab
crontab -e

# Add this line to check every day at 2 AM
0 2 * * * cd /home/sin/workx/Ansible && ./scripts/check-centos6-ansible.sh >> logs/health-check.log 2>&1
```

## Troubleshooting

### Script shows "No servers found"
- Check that the group name in the script matches your inventory
- Current group name: `ultra_centos6`

### All servers show as dead
- Check SSH key permissions: `ls -la /home/sin/Documents/invisible/ssh/Yuki/hosting-20210903`
- Verify network connectivity
- Check firewall rules

### Timeout errors
- Increase timeout in script: Change `TIMEOUT=5` to `TIMEOUT=10`
- Reduce parallel jobs: Change `PARALLEL_JOBS=20` to `PARALLEL_JOBS=10`

## Best Practices

1. **Run Ansible-based check** for accurate results before major operations
2. **Keep dead server inventory** for troubleshooting and tracking
3. **Re-check periodically** as servers may come back online
4. **Update main inventory** by replacing dead servers or fixing issues
5. **Document reasons** for dead servers (maintenance, decommissioned, etc.)

## Integration with Ansible

After running the health check, you can update your main workflow:

```bash
# 1. Check server health
./scripts/check-centos6-ansible.sh

# 2. Run operations only on live servers
ansible -i inventory/hosts.centos6.live.ini ultra_centos6 -m raw -a "sudo yum update -y"

# 3. Investigate dead servers
cat inventory/hosts.centos6.die.ini
```
