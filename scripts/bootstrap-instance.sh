#!/bin/bash
# bootstrap-instance.sh
# Automates the setup of a new school instance by generating configuration.
# Usage:
#   INSTANCE_SCHOOL_NAME="My School" ./scripts/bootstrap-instance.sh

set -e

echo "Bootstrapping new school instance..."

# 1. Generate Configuration
if [ ! -f "./config/instance.example.json" ]; then
  echo "Error: config/instance.example.json not found."
  exit 1
fi

echo "Generating config/instance.json from template..."
# We use the node script to handle JSON parsing and replacement safely
if [ -f "./scripts/generate-config.js" ]; then
  node ./scripts/generate-config.js
else
  echo "Error: scripts/generate-config.js not found."
  exit 1
fi

echo "Configuration generated at config/instance.json"

# 2. Placeholder Instructions for Next Steps
echo ""
echo "========================================================"
echo "Instance Bootstrapped Successfully!"
echo "========================================================"
echo "Next Steps:"
echo "1. Create a new Supabase project for this school."
echo "2. Get the SUPABASE_URL and SUPABASE_SERVICE_KEY."
echo "3. Run the schema migration:"
echo "   SUPABASE_URL=... SUPABASE_SERVICE_KEY=... ./scripts/apply-schema.sh"
echo "4. Push this repository to a new GitHub repo (if isolating code) or deploy branch."
echo "5. Set up GitHub Secrets for CI/CD."
echo "========================================================"
