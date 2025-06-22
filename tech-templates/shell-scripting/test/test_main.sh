#!/bin/sh
# Test script for main.sh

set -eu

output=$(./main.sh)
echo "$output" | grep -q "----------------------" && \
    echo "$output" | grep -q "\[INFO\] Hello from Shell Scripting Template!" && \
    echo "PASS" || { echo "FAIL"; exit 1; }
