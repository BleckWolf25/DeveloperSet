#!/opt/homebrew/bin/bash

# DeveloperSet - iCloud Sync Prevention Utility
# version: 1.0
# author: BleckWolf25
# license: MIT
# contributors:
# Prevents iCloud from syncing development directories to avoid conflicts
# Usage: ./icloud_disable.sh [OPTIONS] /path/to/directory
# Dependencies: logger.sh (for logging), xattr (for extended attributes)

set -euo pipefail

# Source logging utilities if available
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LOGGER_PATH="${SCRIPT_DIR}/../core/logger.sh"

if [[ -f "$LOGGER_PATH" ]]; then
  # shellcheck source=../core/logger.sh
  source "$LOGGER_PATH"
else
  # Fallback logging functions if logger is not available
  log_info() { echo "ℹ️  $1"; }
  log_success() { echo "✅ $1"; }
  log_warn() { echo "⚠️  $1"; }
  log_error() { echo "❌ $1" >&2; }
  log_debug() { [[ "${DEBUG:-0}" == "1" ]] && echo "🔍 $1" >&2 || true; }
  log_dry_run() { echo "🔍 [DRY-RUN] $1"; }
fi

# Configuration constants
readonly NOSYNC_FILE=".nosync"
readonly ICLOUD_ATTRIBUTES=(
  "com.apple.metadata:com_apple_backup_excludeItem"
  "com.apple.metadata:com_apple_iCloudUpload"
  "com.apple.iCloudUpload"
  "com.apple.iCloudDownload"
)

# Script options with defaults
DRY_RUN=0
VERBOSE=0
RECURSIVE=0
FORCE=0

# Display usage information
usage() {
  cat <<EOF
Usage: $(basename "$0") [OPTIONS] DIRECTORY [DIRECTORY...]

Prevent iCloud from syncing development directories by:
  • Creating .nosync marker files
  • Removing iCloud-related extended attributes
  • Setting appropriate flags

OPTIONS:
    -d, --dry-run      Show what would be done without making changes
    -v, --verbose      Enable verbose logging output
    -r, --recursive    Process subdirectories recursively
    -f, --force        Continue processing even if some operations fail
    -h, --help         Display this help message

EXAMPLES:
    $(basename "$0") ~/Programming/personal
    $(basename "$0") --recursive ~/Programming
    $(basename "$0") --dry-run --verbose ~/Development

EXIT CODES:
    0  Success
    1  Invalid arguments or usage
    2  Directory access error
    3  iCloud disable operation failed

EOF
}

# Parse command line arguments
parse_arguments() {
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
    -r | --recursive)
      RECURSIVE=1
      shift
      ;;
    -f | --force)
      FORCE=1
      shift
      ;;
    -h | --help)
      usage
      exit 0
      ;;
    --)
      shift
      break
      ;;
    -*)
      log_error "Unknown option: $1"
      usage
      exit 1
      ;;
    *) break ;;
    esac
  done
  # Remaining args are directories
  if [[ $# -eq 0 ]]; then
    log_error "No directory specified."
    usage
    exit 1
  fi
  DIRECTORIES=("$@")
}

# Validate directory exists and is accessible
validate_directory() {
  local dir="$1"

  # Expand tilde to home directory
  dir="${dir/#\~/$HOME}"

  if [[ ! -e "$dir" ]]; then
    log_error "Path does not exist: $dir"
    return 2
  fi

  if [[ ! -d "$dir" ]]; then
    log_error "Path is not a directory: $dir"
    return 2
  fi

  if [[ ! -r "$dir" ]]; then
    log_error "Directory is not readable: $dir"
    return 2
  fi

  if [[ ! -w "$dir" ]]; then
    log_error "Directory is not writable: $dir"
    return 2
  fi

  echo "$dir"
  return 0
}

# Remove iCloud-related extended attributes
remove_icloud_attributes() {
  local target="$1"
  # shellcheck disable=SC2034
  local success=0
  log_debug "Removing iCloud extended attributes from: $target"
  for attr in "${ICLOUD_ATTRIBUTES[@]}"; do
    if xattr -p "$attr" "$target" &>/dev/null; then
      if [[ $DRY_RUN -eq 1 ]]; then
        log_dry_run "Would remove attribute $attr from $target"
      else
        xattr -d "$attr" "$target" && log_debug "Removed $attr from $target"
      fi
    fi
  done
  return 0
}

# Create .nosync marker file
create_nosync_marker() {
  local target="$1"
  local nosync_path="$target/$NOSYNC_FILE"
  if [[ $DRY_RUN -eq 1 ]]; then
    log_dry_run "Would create $nosync_path"
    return 0
  fi
  if [[ -f "$nosync_path" ]]; then
    log_debug "$nosync_path already exists"
    return 0
  fi
  if touch "$nosync_path"; then
    log_debug "Created $nosync_path"
    return 0
  else
    log_error "Failed to create $nosync_path"
    return 1
  fi
}

# Process a single directory for iCloud disabling
process_directory() {
  local dir="$1"
  local dir_normalized
  if ! dir_normalized=$(validate_directory "$dir"); then
    log_error "Invalid directory: $dir"
    return 2
  fi
  log_info "Processing directory: $dir_normalized"
  if ! remove_icloud_attributes "$dir_normalized"; then
    [[ $FORCE -eq 0 ]] && return 3
  fi
  if ! create_nosync_marker "$dir_normalized"; then
    [[ $FORCE -eq 0 ]] && return 3
  fi
  log_success "iCloud sync disabled for: $dir_normalized"
  if [[ $RECURSIVE -eq 1 ]]; then
    while IFS= read -r -d '' subdir; do
      [[ "$subdir" == "$dir_normalized" ]] && continue
      process_directory "$subdir"
    done < <(find "$dir_normalized" -type d -print0)
  fi
  return 0
}

# Main execution function
main() {
  parse_arguments "$@"
  local exit_code=0
  for dir in "${DIRECTORIES[@]}"; do
    if ! process_directory "$dir"; then
      exit_code=3
      [[ $FORCE -eq 0 ]] && break
    fi
  done
  exit $exit_code
}

# Execute main function if script is run directly
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
  main "$@"
fi
