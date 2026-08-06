// Copyright (c) 2026 BleckWolf25. Licensed under the MIT License.

// Package osutil provides low-level OS abstractions, path expansions, privilege checks, and shell execution.
//
// It encapsulates operating system differences between Windows, macOS, and Linux.
package osutil

import (
	"os"
	"path/filepath"
	"strings"
)

// ExpandPath resolves tilde (~) prefixes and environment variables in the provided file path.
func ExpandPath(path string) (string, error) {
	if path == "" {
		return "", nil
	}

	expanded := os.ExpandEnv(path)

	if strings.HasPrefix(expanded, "~") {
		home, err := os.UserHomeDir()
		if err != nil {
			return "", err
		}
		if expanded == "~" {
			return home, nil
		}
		if strings.HasPrefix(expanded, "~/") || strings.HasPrefix(expanded, "~\\") {
			expanded = filepath.Join(home, expanded[2:])
		}
	}

	return filepath.Clean(expanded), nil
}

// EnsureDirExists creates the parent directory of target path if it does not exist.
func EnsureDirExists(path string) error {
	dir := filepath.Dir(path)
	if dir == "." || dir == "/" || dir == "" {
		return nil
	}
	return os.MkdirAll(dir, 0755)
}
