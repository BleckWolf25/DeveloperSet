// Copyright (c) 2026 BleckWolf25. Licensed under the MIT License.

// Package osutil provides low-level OS abstractions, path expansions, privilege checks, and shell execution.
//
// It encapsulates operating system differences between Windows, macOS, and Linux.
package osutil

import (
	"os"
	"os/exec"
	"runtime"
	"strings"
)

// CurrentOS returns the normalized operating system identifier ("windows", "macos", "linux").
func CurrentOS() string {
	switch runtime.GOOS {
	case "darwin":
		return "macos"
	case "windows":
		return "windows"
	default:
		return "linux"
	}
}

// MatchesOS checks if the current operating system matches any entry in the allowed OS slice.
func MatchesOS(allowed []string) bool {
	if len(allowed) == 0 {
		return true
	}
	current := CurrentOS()
	for _, osName := range allowed {
		osName = strings.ToLower(strings.TrimSpace(osName))
		if osName == current || (osName == "darwin" && current == "macos") {
			return true
		}
	}
	return false
}

// IsElevated returns true if the process is running with root or administrator privileges.
func IsElevated() bool {
	if runtime.GOOS == "windows" {
		cmd := exec.Command("net", "session")
		return cmd.Run() == nil
	}
	return os.Geteuid() == 0
}
