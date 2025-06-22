#!/opt/homebrew/bin/bash

# DeveloperSet - Utility Functions
# version: 1.0
# author: BleckWolf25
# license: MIT
# contributors:
# Provides common utility functions for DeveloperSet scripts
# Usage: source core/utils.sh

# Check if a command exists
command_exists() {
  command -v "$1" >/dev/null 2>&1
}

# Print error and exit
fatal() {
  echo "[FATAL] $1" >&2
  exit 1
}

# Validate JSON file
validate_json() {
  local file="$1"
  jq empty "$file" 2>/dev/null
}

# Prompt for user input with optional validation
prompt_input() {
  local prompt="$1"
  local var_name="$2"
  local validation_regex="$3"
  local default_value="$4"
  local input
  while true; do
    read -rp "$prompt " input
    input="${input:-$default_value}"
    if [[ -z "$validation_regex" || "$input" =~ $validation_regex ]]; then
      eval "$var_name=\"$input\""
      break
    else
      echo "Invalid input."
    fi
  done
}

export -f command_exists fatal validate_json prompt_input
