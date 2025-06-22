#!/bin/bash
set -e

# Build the project with CMake
mkdir -p build
cd build
cmake ..
make

# Run the binary
./main

echo "Test completed."
