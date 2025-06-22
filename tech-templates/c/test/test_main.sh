#!/bin/sh
# Simple test for main executable
set -eu

if [ -x ./main ]; then
    ./main | grep -q "Hello from C Project Template" && echo "PASS" || { echo "FAIL"; exit 1; }
else
    echo "main executable not found. Run 'make' first."
    exit 1
fi

# You can safely remove/re-name this file if you want to.