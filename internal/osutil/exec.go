// Copyright (c) 2026 BleckWolf25. Licensed under the MIT License.

// Package osutil provides low-level OS abstractions, path expansions, privilege checks, and shell execution.
//
// It encapsulates operating system differences between Windows, macOS, and Linux.
package osutil

import (
	"bytes"
	"fmt"
	"os/exec"
	"runtime"
)

// RunCommand executes a shell command string using the platform's default shell environment.
func RunCommand(commandStr string, dir string) (string, error) {
	var cmd *exec.Cmd
	if runtime.GOOS == "windows" {
		cmd = exec.Command("powershell", "-NoProfile", "-NonInteractive", "-Command", commandStr)
	} else {
		cmd = exec.Command("sh", "-c", commandStr)
	}

	if dir != "" {
		cmd.Dir = dir
	}

	var out bytes.Buffer
	var errOut bytes.Buffer
	cmd.Stdout = &out
	cmd.Stderr = &errOut

	err := cmd.Run()
	if err != nil {
		return out.String(), fmt.Errorf("command failed (%w): %s", err, errOut.String())
	}

	return out.String(), nil
}

// ExecutableExists returns true if a binary with the specified name exists on the system PATH.
func ExecutableExists(name string) bool {
	_, err := exec.LookPath(name)
	return err == nil
}
