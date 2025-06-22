#!/opt/homebrew/bin/bash

# Bash Utilities Library
# Provides comprehensive logging, error handling, and common functions
# Source this file in your scripts: source "lib/utils.sh"

# Color codes for output formatting
readonly COLOR_RED='\033[0;31m'
readonly COLOR_GREEN='\033[0;32m'
readonly COLOR_YELLOW='\033[1;33m'
readonly COLOR_BLUE='\033[0;34m'
readonly COLOR_PURPLE='\033[0;35m'
readonly COLOR_CYAN='\033[0;36m'
readonly COLOR_WHITE='\033[1;37m'
readonly COLOR_RESET='\033[0m'

# Log level constants
readonly LOG_LEVEL_DEBUG=0
readonly LOG_LEVEL_INFO=1
readonly LOG_LEVEL_WARN=2
readonly LOG_LEVEL_ERROR=3

# Default log level (can be overridden)
declare -g LOG_LEVEL="${LOG_LEVEL:-INFO}"

# Convert log level string to number
get_log_level_num() {
  case "${1^^}" in
  DEBUG) echo $LOG_LEVEL_DEBUG ;;
  INFO) echo $LOG_LEVEL_INFO ;;
  WARN) echo $LOG_LEVEL_WARN ;;
  ERROR) echo $LOG_LEVEL_ERROR ;;
  *) echo $LOG_LEVEL_INFO ;;
  esac
}

# Check if message should be logged based on current log level
should_log() {
  local msg_level_num current_level_num
  msg_level_num=$(get_log_level_num "$1")
  current_level_num=$(get_log_level_num "$LOG_LEVEL")
  [[ $msg_level_num -ge $current_level_num ]]
}

# Core logging function with timestamp and formatting
log_message() {
  local level="$1"
  shift
  local color="$1"
  shift
  local timestamp

  if ! should_log "$level"; then
    return 0
  fi

  timestamp=$(date '+%Y-%m-%d %H:%M:%S')
  echo -e "${color}[$timestamp] [$level]${COLOR_RESET} $*" >&2
}

# Logging functions
log_debug() {
  log_message "DEBUG" "$COLOR_PURPLE" "$@"
}

log_info() {
  log_message "INFO" "$COLOR_CYAN" "$@"
}

log_warn() {
  log_message "WARN" "$COLOR_YELLOW" "$@"
}

log_error() {
  log_message "ERROR" "$COLOR_RED" "$@"
}

log_success() {
  log_message "INFO" "$COLOR_GREEN" "$@"
}

# Die function for fatal errors
die() {
  log_error "$@"
  exit 1
}

# Check if command exists
command_exists() {
  command -v "$1" >/dev/null 2>&1
}

# Require command or exit with error
require_command() {
  local cmd="$1"
  local install_hint="${2:-}"

  if ! command_exists "$cmd"; then
    log_error "Required command '$cmd' not found"
    [[ -n "$install_hint" ]] && log_info "Install with: $install_hint"
    exit 1
  fi
}

# Check if script is running as root
is_root() {
  [[ $EUID -eq 0 ]]
}

# Require root privileges
require_root() {
  if ! is_root; then
    die "This script must be run as root. Use: sudo $0"
  fi
}

# Require non-root user
require_non_root() {
  if is_root; then
    die "This script should not be run as root"
  fi
}

# File and directory utilities
file_exists() {
  [[ -f "$1" ]]
}

dir_exists() {
  [[ -d "$1" ]]
}

is_readable() {
  [[ -r "$1" ]]
}

is_writable() {
  [[ -w "$1" ]]
}

is_executable() {
  [[ -x "$1" ]]
}

# Create directory with error handling
make_dir() {
  local dir="$1"
  local mode="${2:-755}"

  if ! mkdir -p "$dir"; then
    die "Failed to create directory: $dir"
  fi

  if ! chmod "$mode" "$dir"; then
    log_warn "Failed to set permissions on directory: $dir"
  fi

  log_debug "Created directory: $dir (mode: $mode)"
}

# Safe file operations
safe_copy() {
  local src="$1"
  local dest="$2"

  if ! file_exists "$src"; then
    die "Source file does not exist: $src"
  fi

  if ! cp "$src" "$dest"; then
    die "Failed to copy file: $src -> $dest"
  fi

  log_debug "Copied file: $src -> $dest"
}

# Backup file with timestamp
backup_file() {
  local file="$1"
  local backup_dir="${2:-$(dirname "$file")}"
  local timestamp backup_name

  if ! file_exists "$file"; then
    log_warn "Cannot backup non-existent file: $file"
    return 1
  fi

  timestamp=$(date '+%Y%m%d_%H%M%S')
  backup_name="${backup_dir}/$(basename "$file").backup.$timestamp"

  safe_copy "$file" "$backup_name"
  log_info "Backed up file: $file -> $backup_name"
  echo "$backup_name"
}

# String utilities
trim() {
  local var="$*"
  var="${var#"${var%%[![:space:]]*}"}"
  var="${var%"${var##*[![:space:]]}"}"
  echo "$var"
}

to_upper() {
  echo "${1^^}"
}

to_lower() {
  echo "${1,,}"
}

# Version comparison (semantic versioning)
version_compare() {
  local version1="$1"
  local version2="$2"

  # Simple version comparison for x.y format
  local -a v1_parts v2_parts
  IFS='.' read -ra v1_parts <<<"$version1"
  IFS='.' read -ra v2_parts <<<"$version2"

  local i max_parts
  max_parts=$((${#v1_parts[@]} > ${#v2_parts[@]} ? ${#v1_parts[@]} : ${#v2_parts[@]}))

  for ((i = 0; i < max_parts; i++)); do
    local v1_part="${v1_parts[i]:-0}"
    local v2_part="${v2_parts[i]:-0}"

    if ((v1_part > v2_part)); then
      return 0 # version1 > version2
    elif ((v1_part < v2_part)); then
      return 1 # version1 < version2
    fi
  done

  return 0 # versions are equal
}

# URL validation
is_valid_url() {
  local url="$1"
  local regex='^https?://[a-zA-Z0-9][a-zA-Z0-9-]*[a-zA-Z0-9]*(\.[a-zA-Z]{2,})+(/.*)?$'
  [[ $url =~ $regex ]]
}

# Email validation
is_valid_email() {
  local email="$1"
  local regex='^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$'
  [[ $email =~ $regex ]]
}

# Process utilities
is_process_running() {
  local process_name="$1"
  pgrep -f "$process_name" >/dev/null 2>&1
}

wait_for_process() {
  local process_name="$1"
  local timeout="${2:-30}"
  local count=0

  log_info "Waiting for process: $process_name (timeout: ${timeout}s)"

  while ! is_process_running "$process_name"; do
    if ((count >= timeout)); then
      log_error "Timeout waiting for process: $process_name"
      return 1
    fi
    sleep 1
    ((count++))
  done

  log_info "Process found: $process_name"
  return 0
}

# Network utilities
is_port_open() {
  local host="$1"
  local port="$2"
  local timeout="${3:-5}"

  if command_exists nc; then
    nc -z -w"$timeout" "$host" "$port" 2>/dev/null
  elif command_exists telnet; then
    timeout "$timeout" telnet "$host" "$port" </dev/null >/dev/null 2>&1
  else
    log_warn "Neither nc nor telnet available for port checking"
    return 1
  fi
}

# Wait for service to be available
wait_for_service() {
  local host="$1"
  local port="$2"
  local timeout="${3:-60}"
  local count=0

  log_info "Waiting for service: $host:$port (timeout: ${timeout}s)"

  while ! is_port_open "$host" "$port"; do
    if ((count >= timeout)); then
      log_error "Timeout waiting for service: $host:$port"
      return 1
    fi
    sleep 1
    ((count++))
  done

  log_info "Service available: $host:$port"
  return 0
}

# Progress bar utility
progress_bar() {
  local current="$1"
  local total="$2"
  local width="${3:-50}"
  local prefix="${4:-Progress}"

  local percent=$((current * 100 / total))
  local filled=$((current * width / total))
  local empty=$((width - filled))

  printf "\r%s: [" "$prefix"
  # shellcheck disable=SC2183
  printf "%*s" "$filled" | tr ' ' '='
  # shellcheck disable=SC2183
  printf "%*s" "$empty" | tr ' ' '-'
  printf "] %d%%" "$percent"

  if ((current == total)); then
    echo
  fi
}

# Retry mechanism
retry() {
  local -r max_attempts="$1"
  shift
  local -r delay="$1"
  shift
  local attempt=1

  while ((attempt <= max_attempts)); do
    if "$@"; then
      return 0
    fi

    log_warn "Attempt $attempt failed. Retrying in ${delay}s..."
    sleep "$delay"
    ((attempt++))
  done

  log_error "All $max_attempts attempts failed"
  return 1
}

# Configuration file parsing
parse_config() {
  local config_file="$1"

  if ! file_exists "$config_file"; then
    log_warn "Configuration file not found: $config_file"
    return 1
  fi

  # Source the config file in a subshell to avoid polluting current environment
  # This is a simple implementation - consider using a proper config parser for complex needs
  while IFS='=' read -r key value; do
    # Skip comments and empty lines
    [[ $key =~ ^[[:space:]]*# ]] && continue
    [[ -z $key ]] && continue

    # Remove leading/trailing whitespace
    key=$(trim "$key")
    value=$(trim "$value")

    # Remove quotes from value if present
    value="${value%\"}"
    value="${value#\"}"
    value="${value%\'}"
    value="${value#\'}"

    # Export the variable
    export "$key"="$value"
    log_debug "Config: $key=$value"
  done <"$config_file"
}

# Cleanup utilities
cleanup_temp_files() {
  local temp_pattern="${1:-/tmp/${SCRIPT_NAME:-script}.*}"

  log_debug "Cleaning up temporary files: $temp_pattern"
  rm -f $temp_pattern 2>/dev/null || true
}

# System information
get_os() {
  case "$(uname -s)" in
  Darwin) echo "macos" ;;
  Linux) echo "linux" ;;
  CYGWIN* | MINGW* | MSYS*) echo "windows" ;;
  *) echo "unknown" ;;
  esac
}

get_arch() {
  case "$(uname -m)" in
  x86_64 | amd64) echo "x64" ;;
  arm64 | aarch64) echo "arm64" ;;
  armv7l) echo "arm" ;;
  i386 | i686) echo "x86" ;;
  *) echo "unknown" ;;
  esac
}

# Lock file utilities
acquire_lock() {
  local lock_file="$1"
  local timeout="${2:-30}"
  local count=0

  while ! (
    set -C
    echo $$ >"$lock_file"
  ) 2>/dev/null; do
    if ((count >= timeout)); then
      die "Failed to acquire lock: $lock_file"
    fi
    log_info "Waiting for lock: $lock_file"
    sleep 1
    ((count++))
  done

  log_debug "Acquired lock: $lock_file"
}

release_lock() {
  local lock_file="$1"

  if file_exists "$lock_file"; then
    rm -f "$lock_file"
    log_debug "Released lock: $lock_file"
  fi
}

# Initialization message
log_debug "Utilities library loaded"
