#!/opt/homebrew/bin/bash

# DeveloperSet - Universal Installer
# version: 1.0
# author: BleckWolf25
# license: MIT
# contributors:
# This script bootstraps your environment by running the main setup script.
# Usage: ./install.sh
# depends on: setup/bootstrap.sh

set -euo pipefail

# Welcome message
cat <<'EOF'
========================================
  🚀 DeveloperSet Universal Installer
========================================


EOF

# Ensure scripts are executable
chmod +x setup/*.sh

# Run the main bootstrap script
if [[ -f "./setup/bootstrap.sh" ]]; then
  if [[ $EUID -eq 0 ]]; then
    echo "========================================================"
    echo "⚠️  Do not run as root! Use regular user privileges."
    echo "========================================================"
    exit 1
  fi
  ./setup/bootstrap.sh
else
  echo "Error: setup/bootstrap.sh not found!" >&2
  exit 1
fi

cat <<'EOF'

🎉 Setup complete! See README.md and docs/ for more info.
EOF
