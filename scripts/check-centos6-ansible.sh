#!/bin/bash
# Ansible-based script to check CentOS 6 server availability
# Uses Ansible's raw module for checking

INVENTORY_FILE="inventory/hosts.ini"
LIVE_INVENTORY="resources/ultra_centos6/hosts.centos6.live.ini"
DEAD_INVENTORY="resources/ultra_centos6/hosts.centos6.die.ini"
GROUP_NAME="ultra_centos6"
TEMP_DIR=$(mktemp -d)

# Colors
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo "=========================================="
echo "CentOS 6 Server Availability Check (Ansible)"
echo "=========================================="
echo ""

# Run ansible to check all servers
echo "Running Ansible connectivity check..."
ansible "$GROUP_NAME" -m raw -a "echo 'alive'" -o > "$TEMP_DIR/ansible_output.txt" 2>&1

# Parse results
echo ""
echo "Parsing results..."

# Extract live servers (raw module returns CHANGED on success)
grep -E "CHANGED|SUCCESS" "$TEMP_DIR/ansible_output.txt" | awk '{print $1}' | sort > "$TEMP_DIR/live_hosts.txt"

# Extract dead servers
grep -E "UNREACHABLE|FAILED" "$TEMP_DIR/ansible_output.txt" | awk '{print $1}' | sort > "$TEMP_DIR/dead_hosts.txt"

# Count results
LIVE_COUNT=$(wc -l < "$TEMP_DIR/live_hosts.txt" 2>/dev/null || echo 0)
DEAD_COUNT=$(wc -l < "$TEMP_DIR/dead_hosts.txt" 2>/dev/null || echo 0)
TOTAL_COUNT=$((LIVE_COUNT + DEAD_COUNT))

echo ""
echo "=========================================="
echo "Results Summary"
echo "=========================================="
echo -e "${GREEN}Live servers:${NC} $LIVE_COUNT"
echo -e "${RED}Dead servers:${NC} $DEAD_COUNT"
echo "Total checked: $TOTAL_COUNT"
echo ""

# Function to get server details from inventory
get_server_line() {
    local hostname="$1"
    grep "^${hostname} " "$INVENTORY_FILE"
}

# Create live inventory
cat > "$LIVE_INVENTORY" << EOF
# Live CentOS 6 Servers
# Generated: $(date)
# Total: $LIVE_COUNT servers

[$GROUP_NAME]
EOF

if [ -s "$TEMP_DIR/live_hosts.txt" ]; then
    while read -r hostname; do
        get_server_line "$hostname" >> "$LIVE_INVENTORY"
    done < "$TEMP_DIR/live_hosts.txt"
else
    echo "# No live servers found" >> "$LIVE_INVENTORY"
fi

# Create dead inventory
cat > "$DEAD_INVENTORY" << EOF
# Dead/Unreachable CentOS 6 Servers
# Generated: $(date)
# Total: $DEAD_COUNT servers

[$GROUP_NAME]
EOF

if [ -s "$TEMP_DIR/dead_hosts.txt" ]; then
    while read -r hostname; do
        get_server_line "$hostname" >> "$DEAD_INVENTORY"
    done < "$TEMP_DIR/dead_hosts.txt"
else
    echo "# No dead servers found" >> "$DEAD_INVENTORY"
fi

# Clean up
rm -rf "$TEMP_DIR"

echo "=========================================="
echo "Files Created"
echo "=========================================="
echo -e "${GREEN}✓${NC} $LIVE_INVENTORY ($LIVE_COUNT servers)"
echo -e "${RED}✓${NC} $DEAD_INVENTORY ($DEAD_COUNT servers)"
echo ""

# Show percentage
if [ "$TOTAL_COUNT" -gt 0 ]; then
    LIVE_PERCENT=$((LIVE_COUNT * 100 / TOTAL_COUNT))
    echo "Availability: ${LIVE_PERCENT}%"
fi

echo ""
echo "Done!"
