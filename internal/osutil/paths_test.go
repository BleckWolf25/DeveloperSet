// Copyright (c) 2026 BleckWolf25. Licensed under the MIT License.

// Package osutil provides low-level OS abstractions, path expansions, privilege checks, and shell execution.
package osutil

import (
	"os"
	"path/filepath"
	"testing"
)

func TestExpandPath(t *testing.T) {
	home, err := os.UserHomeDir()
	if err != nil {
		t.Fatalf("failed to get user home dir: %v", err)
	}

	expanded, err := ExpandPath("~/Projects")
	if err != nil {
		t.Fatalf("ExpandPath failed: %v", err)
	}

	expected := filepath.Join(home, "Projects")
	if expanded != expected {
		t.Errorf("expected %s, got %s", expected, expanded)
	}
}
