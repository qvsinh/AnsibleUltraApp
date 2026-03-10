#!/bin/bash
# Script to check which CentOS 6 servers are alive or dead
# Separates them into live and dead inventory files

INVENTORY_FILE="inventory/hosts.ini"
LIVE_INVENTORY="inventory/hosts.centos6.live.ini"
DEAD_INVENTORY="inventory/hosts.centos6.die.ini"
GROUP_NAME="ultra_centos6"
TIMEOUT=5
PARALLEL_JOBS=20

# Colors for output
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo "=========================================="
echo "CentOS 6 Server Availability Check"
echo "=========================================="
echo ""

# Create temporary files
TEMP_LIVE=$(mktemp)
TEMP_DEAD=$(mktemp)

# Extract servers from inventory
echo "Extracting servers from inventory..."
SERVERS=$(awk "/^\[${GROUP_NAME}\]/,/^\[/ {if (\$1 !~ /^\[/ && \$1 != \"\") print \$0}" "$INVENTORY_FILE" | grep -v "^#" | grep -v "^$")

if [ -z "$SERVERS" ]; then
    echo -e "${RED}Error: No servers found in [$GROUP_NAME] group${NC}"
    exit 1
fi

TOTAL_SERVERS=$(echo "$SERVERS" | wc -l)
echo "Found $TOTAL_SERVERS servers to check"
echo ""

# Function to check a single server
check_server() {
    local line="$1"
    local hostname=$(echo "$line" | awk '{print $1}')
    local ip=$(echo "$line" | awk '{for(i=1;i<=NF;i++) if($i ~ /^ansible_host=/) {sub(/ansible_host=/,"",$i); print $i}}')
    
    if [ -z "$ip" ]; then
        echo -e "${RED}✗${NC} $hostname - No IP found"
        echo "$line" >> "$TEMP_DEAD"
        return 1
    fi
    
    # Try to ping the server
    if ping -c 1 -W "$TIMEOUT" "$ip" > /dev/null 2>&1; then
        echo -e "${GREEN}✓${NC} $hostname ($ip) - ALIVE"
        echo "$line" >> "$TEMP_LIVE"
        return 0
    else
        echo -e "${RED}✗${NC} $hostname ($ip) - DEAD"
        echo "$line" >> "$TEMP_DEAD"
        return 1
    fi
}

export -f check_server
export TEMP_LIVE TEMP_DEAD TIMEOUT GREEN RED NC

# Check all servers in parallel
echo "Checking servers (timeout: ${TIMEOUT}s, parallel: ${PARALLEL_JOBS})..."
echo ""

echo "$SERVERS" | xargs -I {} -P "$PARALLEL_JOBS" bash -c 'check_server "{}"'

echo ""
echo "=========================================="
echo "Results Summary"
echo "=========================================="

# Count results
LIVE_COUNT=$(wc -l < "$TEMP_LIVE" 2>/dev/null || echo 0)
DEAD_COUNT=$(wc -l < "$TEMP_DEAD" 2>/dev/null || echo 0)

echo -e "${GREEN}Live servers:${NC} $LIVE_COUNT"
echo -e "${RED}Dead servers:${NC} $DEAD_COUNT"
echo "Total checked: $TOTAL_SERVERS"
echo ""

# Create live inventory file
echo "Creating $LIVE_INVENTORY..."
cat > "$LIVE_INVENTORY" << EOF
# Live CentOS 6 Servers
# Generated: $(date)
# Total: $LIVE_COUNT servers

[$GROUP_NAME]
EOF

if [ -s "$TEMP_LIVE" ]; then
    sort "$TEMP_LIVE" >> "$LIVE_INVENTORY"
else
    echo "# No live servers found" >> "$LIVE_INVENTORY"
fi

# Create dead inventory file
echo "Creating $DEAD_INVENTORY..."
cat > "$DEAD_INVENTORY" << EOF
# Dead/Unreachable CentOS 6 Servers
# Generated: $(date)
# Total: $DEAD_COUNT servers

[$GROUP_NAME]
EOF

if [ -s "$TEMP_DEAD" ]; then
    sort "$TEMP_DEAD" >> "$DEAD_INVENTORY"
else
    echo "# No dead servers found" >> "$DEAD_INVENTORY"
fi

# Clean up
rm -f "$TEMP_LIVE" "$TEMP_DEAD"

echo ""
echo "=========================================="
echo "Files Created"
echo "=========================================="
echo -e "${GREEN}✓${NC} $LIVE_INVENTORY ($LIVE_COUNT servers)"
echo -e "${RED}✓${NC} $DEAD_INVENTORY ($DEAD_COUNT servers)"
echo ""

# Show percentage
if [ "$TOTAL_SERVERS" -gt 0 ]; then
    LIVE_PERCENT=$((LIVE_COUNT * 100 / TOTAL_SERVERS))
    echo "Availability: ${LIVE_PERCENT}%"
fi

echo ""
echo "Done!"
