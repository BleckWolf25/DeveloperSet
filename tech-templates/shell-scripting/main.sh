#!/bin/sh
# Main entry for Shell Scripting Template
# Compatible with POSIX sh, Bash, or Zsh

set -eu

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=lib/helpers.sh
. "$SCRIPT_DIR/lib/helpers.sh"

usage() {
    print_usage
    printf '  -h, --help    Show help\n'
}

while [ $# -gt 0 ]; do
    case "$1" in
        -h|--help)
            usage
            exit 0
            ;;
        *)
            abort "Unknown option: $1"
            ;;
    esac
    shift
done

print_separator
log_info "Hello from Shell Scripting Template!"
