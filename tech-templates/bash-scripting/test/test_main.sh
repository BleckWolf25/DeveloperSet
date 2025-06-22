#!/opt/homebrew/bin/bash

# Test script for main.sh using utils.sh
# shellcheck source=../lib/utils.sh

# Set strict mode for better error handling
set -euo pipefail
IFS=$'\n\t'

readonly SCRIPT_DIR
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/../lib/utils.sh"

pass_count=0
fail_count=0

test_hello() {
  if ../main.sh | grep -q "Hello from Bash Scripting Template"; then
    log_success "[test_hello] PASS"
    ((pass_count++))
  else
    log_error "[test_hello] FAIL"
    ((fail_count++))
  fi
}

test_help() {
  if ../main.sh --help | grep -q "Usage:"; then
    log_success "[test_help] PASS"
    ((pass_count++))
  else
    log_error "[test_help] FAIL"
    ((fail_count++))
  fi
}

test_version() {
  if ../main.sh --version | grep -q "version"; then
    log_success "[test_version] PASS"
    ((pass_count++))
  else
    log_error "[test_version] FAIL"
    ((fail_count++))
  fi
}

test_invalid_command() {
  if ../main.sh foobar 2>&1 | grep -q "Unknown command"; then
    log_success "[test_invalid_command] PASS"
    ((pass_count++))
  else
    log_error "[test_invalid_command] FAIL"
    ((fail_count++))
  fi
}

main() {
  test_hello
  test_help
  test_version
  test_invalid_command

  log_info "Tests passed: $pass_count"
  log_info "Tests failed: $fail_count"

  if ((fail_count > 0)); then
    exit 1
  fi
  exit 0
}

main "$@"
