# Bash Scripting Project Template

This template provides a best-practice starting point for Bash scripting projects, with modern error handling, colorized logging, and modular utilities.

This README was generated from DeveloperSet Project, which helps developers to program on macOS and reduce the amount of time spent.

## Structure
- `main.sh` — Main script entry point
- `lib/` — Reusable functions and modules (see `lib/utils.sh` for advanced utilities)
- `test/` — Test scripts (see `test/test_main.sh` for testing)
- `config/` — Configuration files
- `.gitignore` — Ignore common shell artifacts

## Usage
```sh
chmod +x main.sh
./main.sh [options] [command]
```

## Features
- Colorized, leveled logging (DEBUG, INFO, WARN, ERROR, SUCCESS)
- Usage/help output and version info
- Strict mode (`set -euo pipefail`)
- Modular structure with reusable utilities
- Robust error handling and cleanup
- Config file support
- Project initialization and validation commands
- Test script with logging

## Example Commands
```sh
./main.sh example
./main.sh validate
./main.sh init
./main.sh --help
```

---
Customize as needed for your project!
