#!/opt/homebrew/bin/bash

set -euo pipefail

# DeveloperSet - Folder Creator
# version: 1.0
# author: BleckWolf25
# license: MIT
# contributors:
# This script creates a structured set of folders based on a JSON configuration file
# Usage: ./folder_creator.sh [-d|--dry-run] [-v|--verbose]
# Dependencies: jq, bash

CONFIG_FILE="config/folders.json"
PERMISSIONS_SCRIPT="setup/permissions.sh"

# Colors for logs
GREEN="\033[0;32m"
YELLOW="\033[1;33m"
RED="\033[0;31m"
CYAN="\033[0;36m"
RESET="\033[0m"

function log() {
  local level="$1"
  local msg="${2:-Unknown error}"
  local color="${3:-$RESET}"
  local timestamp
  timestamp=$(date +"%Y-%m-%d %H:%M:%S")
  echo -e "${color}[${timestamp}] [${level}]${RESET} $msg"
}

function usage() {
  echo -e "Usage: $0 [-d|--dry-run] [-v|--verbose]\n"
  echo "Options:"
  echo "  -d, --dry-run     Show actions without making changes"
  echo "  -v, --verbose     Enable verbose logging"
  exit 1
}

DRY_RUN=0
VERBOSE=0

# Parse CLI flags
while [[ $# -gt 0 ]]; do
  case "$1" in
  -d | --dry-run)
    DRY_RUN=1
    shift
    ;;
  -v | --verbose)
    VERBOSE=1
    shift
    ;;
  *) usage ;;
  esac
done

# Check jq installation
if ! command -v jq >/dev/null 2>&1; then
  log "ERROR" "'jq' is required. Install with 'brew install jq'." "$RED"
  exit 1
fi

# Check jq version
JQ_VERSION=$(jq --version | cut -d- -f2)
if [[ "$(echo -e "$JQ_VERSION\n1.6" | sort -V | head -n1)" != "1.6" ]]; then
  log "ERROR" "jq >= 1.6 is required. Please upgrade with 'brew install jq' or 'brew upgrade jq'." "$RED"
  exit 1
fi

if [[ ! -f "$CONFIG_FILE" ]]; then
  log "ERROR" "Config file '$CONFIG_FILE' not found." "$RED"
  exit 1
fi

if [[ ! -x "$PERMISSIONS_SCRIPT" ]]; then
  log "WARN" "Permissions script '$PERMISSIONS_SCRIPT' not found or not executable; skipping perms." "$YELLOW"
  # don't exit—just skip perms
  PERMISSIONS_SCRIPT=""
fi

ROOT=$(jq -r '.root' "$CONFIG_FILE" | sed "s|~|$HOME|")

log "INFO" "Starting folder creation under: $ROOT" "$CYAN"

if [[ "$DRY_RUN" -eq 0 ]]; then
  mkdir -p "$ROOT"
  log "INFO" "Created root folder: $ROOT" "$GREEN"
else
  log "DRY-RUN" "Would create root folder: $ROOT" "$YELLOW"
fi

# Loop over folders
jq -r '.structure | to_entries[] | select(.value.enabled == true) | .key' "$CONFIG_FILE" | while read -r folder; do
  FOLDER_PATH="$ROOT/$folder"
  if [[ -z "$folder" ]]; then
    log "WARN" "Skipping empty or invalid folder entry." "$YELLOW"
    continue
  fi
  if [[ "$DRY_RUN" -eq 0 ]]; then
    mkdir -p "$FOLDER_PATH"
    log "INFO" "Created folder: $FOLDER_PATH" "$GREEN"

    if [[ "$VERBOSE" -eq 1 ]]; then
      bash "$PERMISSIONS_SCRIPT" "$FOLDER_PATH"
    else
      if [[ -n "$PERMISSIONS_SCRIPT" && -x "$PERMISSIONS_SCRIPT" ]]; then
        bash "$PERMISSIONS_SCRIPT" "$FOLDER_PATH" >/dev/null 2>&1 || true
      fi
    fi

  else
    log "DRY-RUN" "Would create folder: $FOLDER_PATH" "$YELLOW"
    log "DRY-RUN" "Would set permissions on: $FOLDER_PATH" "$YELLOW"
  fi

done

log "SUCCESS" "All folders created and permissions set." "$GREEN"

exit 0
