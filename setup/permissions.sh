#!/opt/homebrew/bin/bash

# DeveloperSet - Directory Permissions Manager
# version: 1.0
# author: BleckWolf25
# license: MIT
# contributors:
# Sets secure permissions and prevents iCloud syncing for development directories
# Usage: ./permissions.sh [OPTIONS] /path/to/directory [PERMISSION_MODE]
# dependencies: logger.sh, icloud_disable.sh

set -euo pipefail

# Source logging utilities if available
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LOGGER_PATH="${SCRIPT_DIR}/../core/logger.sh"
ICLOUD_DISABLE_SCRIPT="${SCRIPT_DIR}/icloud_disable.sh"

if [[ -f "$LOGGER_PATH" ]]; then
  # shellcheck source=../core/logger.sh
  # shellcheck disable=SC1090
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

# Permission presets for different use cases
declare -A PERMISSION_PRESETS=(
  [secure]="700"        # Owner read/write/execute only
  [private]="750"       # Owner full, group read/execute
  [shared]="755"        # Owner full, group/others read/execute
  [collaborative]="775" # Owner/group full, others read/execute
  [public]="755"        # Standard public directory permissions
)

# Default configuration
DEFAULT_PERMISSION="secure"
DRY_RUN=0
VERBOSE=0
RECURSIVE=0
DISABLE_ICLOUD=1
FORCE=0
VERIFY_PERMISSIONS=1

# Display usage information
usage() {
  cat <<EOF
Usage: $(basename "$0") [OPTIONS] DIRECTORY [PERMISSION_MODE]

Set secure permissions on development directories and optionally disable iCloud sync.

PERMISSION_MODE can be:
    secure (700)        - Owner only (default for development)
    private (750)       - Owner full, group read/execute
    shared (755)        - Standard shared directory
    collaborative (775) - Owner and group full access
    public (755)        - Public readable directory
    XXX                 - Custom octal permission (e.g., 644, 755)

OPTIONS:
    -d, --dry-run          Show what would be done without making changes
    -v, --verbose          Enable verbose logging output
    -r, --recursive        Apply permissions recursively to subdirectories
    -f, --force           Continue processing even if some operations fail
    --no-icloud-disable   Skip iCloud sync disabling
    --no-verify           Skip permission verification after setting
    -h, --help            Display this help message

EXAMPLES:
    $(basename "$0") ~/Programming/personal
    $(basename "$0") --recursive ~/Programming shared
    $(basename "$0") --dry-run ~/Development collaborative

EXIT CODES:
    0  Success
    1  Invalid arguments
    2  Directory access error
    3  Permission setting failed
    4  iCloud disabling failed

EOF
}

# Parse command line arguments
parse_arguments() {
  local directories=()
  local permission_mode=""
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
    --no-icloud-disable)
      DISABLE_ICLOUD=0
      shift
      ;;
    --no-verify)
      VERIFY_PERMISSIONS=0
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
    *)
      directories+=("$1")
      shift
      ;;
    esac
  done
  # If last argument looks like a permission mode, treat it as such
  if [[ ${#directories[@]} -gt 1 && "${directories[-1]}" =~ ^(secure|private|shared|collaborative|public|[0-7]{3,4})$ ]]; then
    permission_mode="${directories[-1]}"
    unset 'directories[-1]'
  fi
  if [[ -z "$permission_mode" ]]; then
    permission_mode="$DEFAULT_PERMISSION"
  fi
  if [[ ${#directories[@]} -eq 0 ]]; then
    log_error "No directory specified."
    usage
    exit 1
  fi
  PARSED_DIRECTORIES=("${directories[@]}")
  PARSED_PERMISSION_MODE="$permission_mode"
}

# Resolve permission mode to octal value
resolve_permission_mode() {
  local mode="$1"
  # Check if it's a preset name
  if [[ -n "${PERMISSION_PRESETS[$mode]:-}" ]]; then
    printf '%s\n' "${PERMISSION_PRESETS[$mode]}"
    return 0
  fi
  # Check if it's a valid octal permission
  if [[ "$mode" =~ ^[0-7]{3,4}$ ]]; then
    printf '%s\n' "$mode"
    return 0
  fi
  log_error "Invalid permission mode: $mode"
  log_info "Valid modes: ${!PERMISSION_PRESETS[*]} or octal (e.g., 755)"
  return 1
}

# Validate directory exists and is accessible
validate_directory() {
  local dir="$1"
  dir="${dir/#\~/$HOME}"
  if [[ ! -e "$dir" ]]; then
    log_error "Directory does not exist: $dir"
    return 2
  fi
  if [[ ! -d "$dir" ]]; then
    log_error "Not a directory: $dir"
    return 2
  fi
  if [[ ! -r "$dir" || ! -w "$dir" ]]; then
    log_error "No read/write access: $dir"
    return 2
  fi
  printf '%s\n' "$dir"
  return 0
}

# Set permissions on directory
set_directory_permissions() {
  local dir="$1"
  local mode="$2"
  if [[ $DRY_RUN -eq 1 ]]; then
    log_dry_run "Would set permissions $mode on $dir"
    return 0
  fi
  if chmod "$mode" -- "$dir"; then
    log_debug "Set permissions $mode on $dir"
    return 0
  else
    log_error "Failed to set permissions on $dir"
    return 3
  fi
}

# Verify permissions were set correctly
verify_permissions() {
  local dir="$1"
  local mode="$2"
  local actual
  # shellcheck disable=SC2012
  actual=$(stat -f %p -- "$dir" | tail -c 4)
  if [[ "$actual" == "$mode" ]]; then
    log_debug "Verified permissions $mode on $dir"
    return 0
  else
    log_warn "Permissions on $dir are $actual, expected $mode"
    return 1
  fi
}

# Call iCloud disable script if available and enabled
disable_icloud_sync() {
  local dir="$1"
  if [[ $DISABLE_ICLOUD -eq 1 ]]; then
    bash "$ICLOUD_DISABLE_SCRIPT" "$dir"
  fi
}

# Process a single directory
process_directory() {
  local dir="$1"
  local mode="$2"
  local dir_normalized
  if ! dir_normalized=$(validate_directory "$dir"); then
    return 2
  fi
  log_info "Setting permissions on: $dir_normalized"
  set_directory_permissions "$dir_normalized" "$mode"
  if [[ $VERIFY_PERMISSIONS -eq 1 ]]; then
    verify_permissions "$dir_normalized" "$mode"
  fi
  disable_icloud_sync "$dir_normalized"
  if [[ $RECURSIVE -eq 1 ]]; then
    while IFS= read -r -d '' subdir; do
      [[ "$subdir" == "$dir_normalized" ]] && continue
      process_directory "$subdir" "$mode"
    done < <(find "$dir_normalized" -type d -print0)
  fi
  log_success "Permissions set and iCloud disabled for: $dir_normalized"
  return 0
}

# Main execution function
main() {
  parse_arguments "$@"
  local mode
  mode="$PARSED_PERMISSION_MODE"
  # Resolve permission mode to octal
  if [[ -n "${PERMISSION_PRESETS[$mode]:-}" ]]; then
    mode="${PERMISSION_PRESETS[$mode]}"
  fi
  for dir in "${PARSED_DIRECTORIES[@]}"; do
    process_directory "$dir" "$mode"
  done
}

# Execute main function if script is run directly
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
  main "$@"
fi
