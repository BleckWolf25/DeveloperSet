#!/opt/homebrew/bin/bash

# DeveloperSet - Path Utilities
# version: 1.0
# author: BleckWolf25
# license: MIT
# contributors:
# Provides functions for path manipulation and expansion
# This script provides utility functions for path manipulation in DeveloperSet
# Usage: source core/paths.sh

# Expand ~ to $HOME
expand_path() {
  local path="$1"
  echo "${path/#\~/$HOME}"
}

# Join two paths (handles slashes)
join_path() {
  local base="$1"
  local rel="$2"
  if [[ "$base" == */ ]]; then
    echo "$base$rel"
  else
    echo "$base/$rel"
  fi
}

# Get absolute path
abs_path() {
  local path="$1"
  if [[ -d "$path" ]]; then
    (cd "$path" && pwd)
  else
    echo "$(cd "$(dirname "$path")" && pwd)/$(basename "$path")"
  fi
}

export -f expand_path join_path abs_path
