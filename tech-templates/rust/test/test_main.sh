#!/bin/bash
set -e

cargo build

cargo run

echo "Test completed."
