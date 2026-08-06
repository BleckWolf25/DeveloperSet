# Contributing to DeveloperSet

First off, thank you for taking the time to contribute! Contributions from the community help make DeveloperSet more robust, feature-rich, and delightful for developers across Windows, macOS, and Linux.

By participating in this project, you agree to abide by our [Code of Conduct](CODE_OF_CONDUCT.md).

---

## Table of Contents

- [Contributing to DeveloperSet](#contributing-to-developerset)
  - [Table of Contents](#table-of-contents)
  - [How Can I Contribute?](#how-can-i-contribute)
    - [Reporting Bugs](#reporting-bugs)
    - [Suggesting Enhancements](#suggesting-enhancements)
    - [Pull Requests](#pull-requests)
  - [Development Setup](#development-setup)
    - [Prerequisites](#prerequisites)
    - [Setting Up Your Workspace](#setting-up-your-workspace)
    - [Development Commands](#development-commands)
  - [Style \& Code Guidelines](#style--code-guidelines)
    - [Go File Headers \& Package Documentation](#go-file-headers--package-documentation)
    - [Go Coding Style](#go-coding-style)
    - [Commit Messages](#commit-messages)
  - [Testing](#testing)
    - [Writing Unit Tests](#writing-unit-tests)
  - [Security Vulnerabilities](#security-vulnerabilities)

---

## How Can I Contribute?

### Reporting Bugs

We use structured GitHub Issues to track bug reports. Before submitting a bug report, please:

1. Check existing issues to ensure it hasn't been reported or resolved already.
2. Verify system environment details by running `./developerset check`.
3. Open a bug report including:
   - DeveloperSet CLI version / commit (`developerset check` output)
   - Operating system and shell details (Windows PowerShell, macOS zsh, Linux bash)
   - Step-by-step instructions to reproduce
   - Terminal command output and relevant error tracebacks

### Suggesting Enhancements

If you have ideas for new package manager integrations, cross-platform helpers, TUI components, or configuration options:

1. Search open issues to verify your suggestion hasn't been discussed before.
2. Open a Feature Request describing the proposed functionality, the problem it solves, and potential architectural implementation.

### Pull Requests

To submit code changes:

1. **Fork** the repository and create your branch from `main` (e.g., `feat/package-manager-name` or `fix/symlink-permission`).
2. Keep changes focused and modular. Avoid mixing unrelated modifications.
3. Follow the Go style and header guidelines.
4. Ensure your changes compile, format cleanly, and pass all tests and linter checks (`make fmt && make lint && make test`).
5. Submit a Pull Request (PR) with a clear summary of changes and references to any related issues.

---

## Development Setup

DeveloperSet is built using **Go 1.22+**, **Cobra**, **Charm.sh** (`bubbletea`, `lipgloss`, `huh`), and **TOML** specification engines.

### Prerequisites

- **Go** 1.22 or higher
- **Git**
- **Make** (optional, for convenience commands)

### Setting Up Your Workspace

1. **Clone the repository:**

   ```bash
   git clone https://github.com/BleckWolf25/DeveloperSet.git
   cd DeveloperSet
   ```

2. **Download Go dependencies:**

   ```bash
   go mod download
   ```

3. **Build the CLI binary:**

   ```bash
   go build -o developerset .
   ```

4. **Verify the installation:**

   ```bash
   ./developerset check
   ```

### Development Commands

Use the following `make` (or `go`) commands in your project root:

- **Format Go code:**

  ```bash
  make fmt
  # equivalent to: gofmt -s -w .
  ```

- **Run linter and static check:**

  ```bash
  make lint
  # equivalent to: go vet ./... && golangci-lint run
  ```

- **Run unit tests:**

  ```bash
  make test
  # equivalent to: go test -v ./...
  ```

- **Build production binary:**

  ```bash
  make build
  # equivalent to: go build -o developerset .
  ```

- **Test setup simulation (Dry-Run):**

  ```bash
  ./developerset apply --dry-run
  ```

- **Test interactive TUI wizard:**

  ```bash
  ./developerset init
  ```

---

## Style & Code Guidelines

### Go File Headers & Package Documentation

All Go source files MUST begin with the standard BleckWolf25 header snippet (available in `.vscode/shared.code-snippets`):

```go
// Copyright (c) 2026 BleckWolf25. Licensed under the MIT License.

// Package <pkgname> <provides a brief one-line summary of functionality.>
//
// <Detailed explanation of the package purpose, behavior, and high-level architecture.>
package <pkgname>
```

### Go Coding Style

To keep the codebase uniform, readable, and maintainable:

- **Formatting:** Format all code strictly with `gofmt -s -w .` before committing.
- **Naming Conventions:**
  - Packages: Single word, lowercase (e.g., `osutil`, `config`, `symlink`, `packagemgr`).
  - Exported Types & Functions: `PascalCase`.
  - Private Variables & Helper Functions: `camelCase`.
  - Constants & Enums: `PascalCase` or `UPPER_SNAKE_CASE` where appropriate.
- **Error Handling:** Always check and handle errors explicitly. Wrap context where appropriate (`fmt.Errorf("failed to open config: %w", err)`). Do not swallow errors silently.
- **Cross-Platform Compatibility:** Never hardcode OS-specific file paths (`/` vs `\`). Always use `filepath.Join` or `osutil.ExpandPath` for cross-platform path handling.

### Commit Messages

Use prefix tags for commits:

- `feat: ...` for a new feature or command
- `fix: ...` for a bug fix
- `docs: ...` for documentation updates
- `refactor: ...` for code style or internal structural changes
- `test: ...` for adding or updating unit tests
- `chore: ...` for dependency, build, or CI configuration updates

Example:

```text
feat: add pacman package manager router support
```

---

## Testing

DeveloperSet uses Go's native testing framework (`testing`).

### Writing Unit Tests

- Place unit test files alongside the code being tested in files ending with `_test.go` (e.g., `internal/config/parse_test.go`).
- Ensure test functions start with `Test` (e.g., `TestParseConfig`).
- Verify that tests execute cleanly across operating systems with `go test ./...`.

---

## Security Vulnerabilities

Please do not report security vulnerabilities in public issues. Refer to our [Security Policy](SECURITY.md) for instructions on how to report security issues privately.
