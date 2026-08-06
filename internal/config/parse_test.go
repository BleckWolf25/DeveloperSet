// Copyright (c) 2026 BleckWolf25. Licensed under the MIT License.

// Package config handles loading, parsing, template rendering, and validation of .developerset.toml.
package config

import (
	"os"
	"testing"
)

func TestParseConfig(t *testing.T) {
	content := `
[meta]
version = "1.0"
name = "Test Environment"

[folders]
create = ["~/TestFolder"]

[packages]
common = ["git"]

[dotfiles]
strategy = "symlink"
backup = true

[[dotfiles.files]]
src = "test.txt"
dst = "~/test.txt"
`

	tmpFile, err := os.CreateTemp("", "developerset-*.toml")
	if err != nil {
		t.Fatalf("failed to create temp file: %v", err)
	}
	defer os.Remove(tmpFile.Name())

	if _, err := tmpFile.WriteString(content); err != nil {
		t.Fatalf("failed to write temp file: %v", err)
	}
	tmpFile.Close()

	cfg, err := LoadConfig(tmpFile.Name())
	if err != nil {
		t.Fatalf("failed to parse config: %v", err)
	}

	if cfg.Meta.Name != "Test Environment" {
		t.Errorf("expected name 'Test Environment', got '%s'", cfg.Meta.Name)
	}
	if len(cfg.Folders.Create) != 1 || cfg.Folders.Create[0] != "~/TestFolder" {
		t.Errorf("unexpected folders: %v", cfg.Folders.Create)
	}
}
