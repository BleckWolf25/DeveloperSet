#!/opt/homebrew/bin/bash

# DeveloperSet - Centralized Logging Utility
# version: 1.0
# author: BleckWolf25
# license: MIT
# contributors:
# Provides consistent, colorized logging across all scripts
# Usage: source core/logger.sh

set -euo pipefail

# Ensure running in Bash (not sh or other shells)
if [[ -z "${BASH_VERSION:-}" ]]; then
  echo "[logger.sh] Error: This script must be run with Bash (not sh or dash)." >&2
  exit 1
fi

# ANSI Color codes for consistent theming
# Use declare -A for associative arrays in Bash
declare -A LOG_COLORS=(
  [RESET]="\033[0m"
  [BOLD]="\033[1m"
  [DIM]="\033[2m"
  [RED]="\033[0;31m"
  [GREEN]="\033[0;32m"
  [YELLOW]="\033[1;33m"
  [BLUE]="\033[0;34m"
  [MAGENTA]="\033[0;35m"
  [CYAN]="\033[0;36m"
  [WHITE]="\033[1;37m"
  [GRAY]="\033[0;90m"
)

# Log levels with priorities (higher number = higher priority)
readonly -A LOG_LEVELS=(
  [TRACE]=0
  [DEBUG]=1
  [INFO]=2
  [WARN]=3
  [ERROR]=4
  [FATAL]=5
)

# Default log level (can be overridden by LOG_LEVEL env var)
LOG_LEVEL_THRESHOLD=${LOG_LEVEL:-INFO}

# Log format configuration
LOG_SHOW_TIMESTAMP=${LOG_SHOW_TIMESTAMP:-1}
LOG_SHOW_LEVEL=${LOG_SHOW_LEVEL:-1}
LOG_SHOW_SCRIPT=${LOG_SHOW_SCRIPT:-0}

# Internal: Get current timestamp in ISO format
_get_timestamp() {
  date +"%Y-%m-%d %H:%M:%S"
}

# Internal: Get calling script name
_get_script_name() {
  basename "${BASH_SOURCE[2]}" 2>/dev/null || echo "unknown"
}

# Internal: Check if log level should be output
_should_log() {
  local level="$1"
  local level_num="${LOG_LEVELS[$level]:-0}"
  local threshold_num="${LOG_LEVELS[$LOG_LEVEL_THRESHOLD]:-2}"

  [[ $level_num -ge $threshold_num ]]
}

# Internal: Format and output log message
_log_message() {
  local level="$1"
  local message="${2:-Unknown error}"
  local color="${3:-${LOG_COLORS[RESET]}}"
  local output_stream="${4:-1}"

  # Don't log if level is below threshold
  _should_log "$level" || return 0

  local formatted_message=""

  # Add timestamp if enabled
  if [[ $LOG_SHOW_TIMESTAMP -eq 1 ]]; then
    formatted_message+="${LOG_COLORS[GRAY]:-}[$(_get_timestamp)]${LOG_COLORS[RESET]:-} "
  fi

  # Add script name if enabled
  if [[ $LOG_SHOW_SCRIPT -eq 1 ]]; then
    formatted_message+="${LOG_COLORS[DIM]:-}[$(_get_script_name)]${LOG_COLORS[RESET]:-} "
  fi

  # Add log level if enabled
  if [[ $LOG_SHOW_LEVEL -eq 1 ]]; then
    formatted_message+="${color}[${level}]${LOG_COLORS[RESET]:-} "
  fi

  # Add the actual message
  formatted_message+="$message"

  # Output to appropriate stream
  echo -e "$formatted_message" >&"$output_stream"
}

# Public logging functions

# Trace: Very detailed debug information
log_trace() {
  _log_message "TRACE" "$1" "${LOG_COLORS[GRAY]}" 2
}

# Debug: Debug information for development
log_debug() {
  _log_message "DEBUG" "$1" "${LOG_COLORS[BLUE]}" 2
}

# Info: General information messages
log_info() {
  _log_message "INFO" "$1" "${LOG_COLORS[CYAN]}" 1
}

# Warn: Warning messages that don't stop execution
log_warn() {
  _log_message "WARN" "$1" "${LOG_COLORS[YELLOW]}" 2
}

# Error: Error messages that indicate problems
log_error() {
  _log_message "ERROR" "${1:-Unknown error}" "${LOG_COLORS[RED]}" 2
}

# Fatal: Critical errors that should terminate execution
log_fatal() {
  _log_message "FATAL" "${1:-Unknown error}" "${LOG_COLORS[RED]}${LOG_COLORS[BOLD]}" 2
}

# Success: Positive outcome messages
log_success() {
  _log_message "INFO" "✅ $1" "${LOG_COLORS[GREEN]}" 1
}

# Progress: Progress indicators for long operations
log_progress() {
  _log_message "INFO" "🔄 $1" "${LOG_COLORS[BLUE]}" 1
}

# Dry run: Messages for dry-run mode
log_dry_run() {
  _log_message "INFO" "🔍 [DRY-RUN] $1" "${LOG_COLORS[YELLOW]}" 1
}

# Step: Major step indicators
log_step() {
  local step_num="${1:-<no step number>}"
  local step_desc="${2:-<no step description>}"
  _log_message "INFO" "📋 Step $step_num: $step_desc" "${LOG_COLORS[MAGENTA]}" 1
}

# Utility functions for common logging patterns

# Log command execution (with optional dry-run support)
log_exec() {
  local command="$1"
  local dry_run="${2:-0}"

  if [[ $dry_run -eq 1 ]]; then
    log_dry_run "Would execute: $command"
    return 0
  fi

  log_debug "Executing: $command"

  if eval "$command"; then
    log_trace "Command succeeded: $command"
    return 0
  else
    local exit_code=$?
    log_error "Command failed (exit $exit_code): $command"
    return $exit_code
  fi
}

# Log file operations
log_file_op() {
  local operation="${1:-<no operation>}"
  local file_path="${2:-<no file path>}"
  local dry_run="${3:-0}"

  if [[ $dry_run -eq 1 ]]; then
    log_dry_run "$operation: $file_path"
    return 0
  fi

  log_debug "$operation: $file_path"
}

# Log with separator for major sections
log_section() {
  local section_title="$1"
  local sep="=================================================="
  echo -e "${LOG_COLORS[CYAN]:-}$sep${LOG_COLORS[RESET]:-}"
  echo -e "${LOG_COLORS[BOLD]:-}$section_title${LOG_COLORS[RESET]:-}"
  echo -e "${LOG_COLORS[CYAN]:-}$sep${LOG_COLORS[RESET]:-}"
}

# Initialize logging (called automatically when sourced)
_init_logging() {
  # Optionally, set up log file, environment, etc.
  : # No-op for now, placeholder for future expansion
}

# Auto-initialize when sourced
_init_logging

# Export functions for use in other scripts
export -f log_trace log_debug log_info log_warn log_error log_fatal
export -f log_success log_progress log_dry_run log_step log_section
export -f log_exec log_file_op
