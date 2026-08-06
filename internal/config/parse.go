// Copyright (c) 2026 BleckWolf25. Licensed under the MIT License.

// Package config handles loading, parsing, template rendering, and validation of .developerset.toml.
//
// It defines the declarative schema data structures representing folders, packages, dotfiles,
// and execution hooks across platforms.
package config

import (
	"fmt"
	"os"

	"github.com/pelletier/go-toml/v2"
)

// LoadConfig reads, parses, renders templates, and validates a .developerset.toml file.
func LoadConfig(filePath string) (*Config, error) {
	data, err := os.ReadFile(filePath)
	if err != nil {
		return nil, fmt.Errorf("failed to read config file (%s): %w", filePath, err)
	}

	ctx, err := NewTemplateContext()
	if err != nil {
		return nil, fmt.Errorf("failed to initialize template context: %w", err)
	}

	rendered, err := RenderTemplate(string(data), ctx)
	if err != nil {
		return nil, fmt.Errorf("failed to render config template: %w", err)
	}

	var cfg Config
	if err := toml.Unmarshal([]byte(rendered), &cfg); err != nil {
		return nil, fmt.Errorf("TOML syntax or schema error in %s: %w", filePath, err)
	}

	if err := ValidateConfig(&cfg); err != nil {
		return nil, fmt.Errorf("config validation failed: %w", err)
	}

	return &cfg, nil
}

// ValidateConfig enforces structural constraints on the configuration.
func ValidateConfig(cfg *Config) error {
	if cfg.Dotfiles.Strategy != "" && cfg.Dotfiles.Strategy != "symlink" && cfg.Dotfiles.Strategy != "copy" {
		return fmt.Errorf("invalid dotfiles strategy '%s': must be 'symlink' or 'copy'", cfg.Dotfiles.Strategy)
	}

	for idx, item := range cfg.Dotfiles.Files {
		if item.Src == "" {
			return fmt.Errorf("dotfile entry #%d missing 'src'", idx+1)
		}
		if item.Dst == "" {
			return fmt.Errorf("dotfile entry #%d missing 'dst'", idx+1)
		}
	}

	return nil
}
