#!/bin/bash
# Script to verify template generation with group_vars

echo "=========================================="
echo "Template Verification Script"
echo "=========================================="
echo ""

# Method 1: Generate using ansible-playbook
echo "Generating script from template..."
cd /home/sin/workx/Ansible

ansible-playbook playbooks/generate-script-locally.yml

if [ -f scripts/ubuntu/ready/1.install-services-generated.sh ]; then
    echo ""
    echo "=========================================="
    echo "Generated Script Preview (first 50 lines)"
    echo "=========================================="
    head -n 50 scripts/ubuntu/ready/1.install-services-generated.sh
    echo ""
    echo "=========================================="
    echo "Full script location:"
    echo "  scripts/ubuntu/ready/1.install-services-generated.sh"
    echo ""
    echo "To view full script:"
    echo "  cat scripts/ubuntu/ready/1.install-services-generated.sh"
    echo "  vim scripts/ubuntu/ready/1.install-services-generated.sh"
    echo ""
    echo "To check for specific variables:"
    echo "  grep 'SUDO_PASSWORD=' scripts/ubuntu/ready/1.install-services-generated.sh"
    echo "  grep 'DB_PASSWORD=' scripts/ubuntu/ready/1.install-services-generated.sh"
    echo "  grep 'PHP_DEFAULT_VERSION=' scripts/ubuntu/ready/1.install-services-generated.sh"
    echo "=========================================="
else
    echo "❌ Failed to generate script"
    exit 1
fi
