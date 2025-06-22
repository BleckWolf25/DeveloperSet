#!/bin/sh
# Helper functions for shell scripts

#  Print a separator
print_separator() {
    printf '%s\n' "----------------------"
}

# Print info message
log_info() {
    printf '\033[1;34m[INFO]\033[0m %s\n' "$1"
}

# Print warning message
log_warn() {
    printf '\033[1;33m[WARN]\033[0m %s\n' "$1"
}

# Print error message
log_error() {
    printf '\033[1;31m[ERROR]\033[0m %s\n' "$1" >&2
}

# Exit with error message
abort() {
    log_error "$1"
    exit 1
}

# Check if a command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Prompt for yes/no confirmation (returns 0 for yes, 1 for no)
confirm() {
    printf "%s [y/N]: " "$1"
    read ans
    case "$ans" in
        [Yy]*) return 0 ;;
        *) return 1 ;;
    esac
}

# Join array elements with a delimiter (POSIX compliant)
join_by() {
    IFS="$1"; shift; printf '%s' "$*"
}

# Print usage/help message
print_usage() {
    printf '%s\n' "Usage: $0 [options]"
    # Add more usage details as needed
}
