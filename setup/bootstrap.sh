#!/opt/homebrew/bin/bash

# DeveloperSet - Bootstrapper Script
# version: 1.0
# author: BleckWolf25
# license: MIT
# contributors:
# Orchestrates the full environment setup
# Usage: ./bootstrap.sh [OPTIONS]
# Dependencies: folder_creator.sh, dotfiles_linker.sh, logger.sh, utils.sh, paths.sh

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$SCRIPT_DIR/.."

# Source core utilities
source "$PROJECT_ROOT/core/logger.sh"
source "$PROJECT_ROOT/core/utils.sh"
source "$PROJECT_ROOT/core/paths.sh"

log_section "DeveloperSet Bootstrapper"

# Step 1: Create folders
log_step 1 "Creating workspace folders"
bash "$SCRIPT_DIR/folder_creator.sh" "$@" || log_error "folder_creator.sh failed, continuing..."

# Step 2: Set permissions (redundant if folder_creator already does it, but explicit here)
log_step 2 "Setting permissions on workspace folders"
# (Handled by folder_creator.sh, so this can be a placeholder or used for extra folders)

# Step 3: Install language toolchains
log_step 3 "Installing language toolchains and global packages"
bash "$SCRIPT_DIR/toolchain_installer.sh" "$@" || log_error "toolchain_installer.sh failed, continuing..."

# Step 4: Link dotfiles
log_step 4 "Linking dotfiles and configuration files"
bash "$SCRIPT_DIR/dotfiles_linker.sh" "$@" || log_error "dotfiles_linker.sh failed, continuing..."

log_success "Developer environment setup complete!"
