#!/opt/homebrew/bin/bash

# Template: Bash Scripting
# Author: BleckWolf25
# Version: 1.0
# License: MIT
# Description: Modern, robust bash scripting template with comprehensive error handling and utilities

# Enable strict mode for better error detection
set -euo pipefail
IFS=$'\n\t'

# Script metadata and paths
readonly SCRIPT_NAME="$(basename "$0")"
readonly SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly SCRIPT_VERSION="2.0"
readonly MIN_BASH_VERSION="4.0"

# Source utility functions
# shellcheck source=lib/utils.sh
source "${SCRIPT_DIR}/lib/utils.sh"

# Configuration defaults
declare -g CONFIG_FILE="${SCRIPT_DIR}/config/app.conf"
declare -g LOG_LEVEL="${LOG_LEVEL:-INFO}"
declare -g DRY_RUN=false
declare -g VERBOSE=false

# Trap handlers for cleanup
cleanup() {
  local exit_code=$?
  if [[ $exit_code -ne 0 ]]; then
    log_error "Script failed with exit code: $exit_code"
  fi
  # Add any cleanup operations here
  exit $exit_code
}

# Set up signal handlers
trap cleanup EXIT
trap 'log_error "Script interrupted by user"; exit 130' INT TERM

# Version check
check_bash_version() {
  local current_version
  current_version=$(bash --version | head -n1 | grep -oE '[0-9]+\.[0-9]+' | head -n1)

  if ! version_compare "$current_version" "$MIN_BASH_VERSION"; then
    log_error "Bash version $MIN_BASH_VERSION or higher required. Current: $current_version"
    exit 1
  fi
}

# Usage information
usage() {
  cat <<EOF
Usage: $SCRIPT_NAME [OPTIONS] [COMMAND] [ARGS...]

A modern bash scripting template with comprehensive utilities.

OPTIONS:
    -h, --help              Show this help message
    -V, --version          Show version information
    -v, --verbose          Enable verbose output
    -q, --quiet           Suppress non-error output
    -d, --dry-run         Show what would be done without executing
    -c, --config FILE     Use specified config file
    -l, --log-level LEVEL Set log level (DEBUG|INFO|WARN|ERROR)

COMMANDS:
    example               Run example functionality
    validate              Validate environment and dependencies
    init                  Initialize project structure

EXAMPLES:
    $SCRIPT_NAME example
    $SCRIPT_NAME --verbose validate
    $SCRIPT_NAME --dry-run --config custom.conf init

For more information, see the README.md file.
EOF
}

# Version information
version() {
  echo "$SCRIPT_NAME version $SCRIPT_VERSION"
  echo "Bash version: $BASH_VERSION"
  echo "Platform: $(uname -s) $(uname -m)"
}

# Load configuration
load_config() {
  if [[ -f "$CONFIG_FILE" ]]; then
    log_debug "Loading configuration from: $CONFIG_FILE"
    # shellcheck source=/dev/null
    source "$CONFIG_FILE"
  else
    log_debug "No configuration file found at: $CONFIG_FILE"
  fi
}

# Validate environment and dependencies
validate_environment() {
  log_info "Validating environment..."

  # Check required commands
  local required_commands=("jq" "curl" "git")
  local missing_commands=()

  for cmd in "${required_commands[@]}"; do
    if ! command_exists "$cmd"; then
      missing_commands+=("$cmd")
    fi
  done

  if [[ ${#missing_commands[@]} -gt 0 ]]; then
    log_error "Missing required commands: ${missing_commands[*]}"
    log_info "Please install missing dependencies and try again"
    return 1
  fi

  log_success "Environment validation passed"
  return 0
}

# Example function demonstrating template usage
run_example() {
  log_info "Running example functionality..."

  if [[ "$DRY_RUN" == true ]]; then
    log_info "[DRY RUN] Would execute example operations"
    return 0
  fi

  # Demonstrate various utility functions
  log_debug "This is a debug message"
  log_info "Processing data..."
  log_warn "This is a warning"

  # Simulate some work
  local -a items=("item1" "item2" "item3")
  for item in "${items[@]}"; do
    log_info "Processing: $item"
    sleep 0.1 # Simulate work
  done

  log_success "Example completed successfully"
}

# Initialize project structure
init_project() {
  log_info "Initializing project structure..."

  local -a directories=("config" "logs" "data" "tmp")

  for dir in "${directories[@]}"; do
    if [[ "$DRY_RUN" == true ]]; then
      log_info "[DRY RUN] Would create directory: $dir"
    else
      mkdir -p "$dir"
      log_info "Created directory: $dir"
    fi
  done

  # Create sample config file
  if [[ "$DRY_RUN" == true ]]; then
    log_info "[DRY RUN] Would create sample configuration"
  else
    cat >"config/app.conf" <<'EOF'
# Sample configuration file
# Uncomment and modify as needed

# LOG_LEVEL=INFO
# DEFAULT_TIMEOUT=30
# DEBUG_MODE=false
EOF
    log_info "Created sample configuration: config/app.conf"
  fi

  log_success "Project initialization completed"
}

# Main function
main() {
  # Parse command line arguments
  while [[ $# -gt 0 ]]; do
    case $1 in
    -h | --help)
      usage
      exit 0
      ;;
    -V | --version)
      version
      exit 0
      ;;
    -v | --verbose)
      VERBOSE=true
      LOG_LEVEL="DEBUG"
      shift
      ;;
    -q | --quiet)
      LOG_LEVEL="ERROR"
      shift
      ;;
    -d | --dry-run)
      DRY_RUN=true
      log_info "DRY RUN mode enabled"
      shift
      ;;
    -c | --config)
      CONFIG_FILE="$2"
      shift 2
      ;;
    -l | --log-level)
      LOG_LEVEL="$2"
      shift 2
      ;;
    example)
      check_bash_version
      load_config
      run_example
      exit 0
      ;;
    validate)
      check_bash_version
      validate_environment
      exit 0
      ;;
    init)
      check_bash_version
      init_project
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
      log_error "Unknown command: $1"
      usage
      exit 1
      ;;
    esac
  done

  # Default action if no command specified
  log_info "Welcome to the Bash Scripting Template!"
  log_info "Use --help for usage information"
  log_info "Available commands: example, validate, init"
}

# Execute main function if script is run directly
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
  main "$@"
fi
