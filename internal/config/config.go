// Copyright (c) 2026 BleckWolf25. Licensed under the MIT License.

// Package config handles loading, parsing, template rendering, and validation of .developerset.toml.
//
// It defines the declarative schema data structures representing folders, packages, dotfiles,
// and execution hooks across platforms.
package config

import "github.com/BleckWolf25/DeveloperSet/internal/symlink"

// Config represents the complete .developerset.toml specification.
type Config struct {
	Meta     MetaConfig     `toml:"meta"`
	Folders  FoldersConfig  `toml:"folders"`
	Packages PackagesConfig `toml:"packages"`
	Dotfiles DotfilesConfig `toml:"dotfiles"`
	Hooks    HooksConfig    `toml:"hooks"`
}

// MetaConfig holds metadata information about the configuration environment.
type MetaConfig struct {
	Version     string `toml:"version"`
	Name        string `toml:"name"`
	Author      string `toml:"author"`
	Description string `toml:"description"`
}

// FoldersConfig defines directory paths to create.
type FoldersConfig struct {
	Create []string `toml:"create"`
}

// PackagesConfig defines software packages categorized by target operating system.
type PackagesConfig struct {
	Common  []string `toml:"common"`
	Windows []string `toml:"windows"`
	MacOS   []string `toml:"macos"`
	Linux   []string `toml:"linux"`
}

// DotfilesConfig defines dotfile symlinking strategies, backup toggles, and file rules.
type DotfilesConfig struct {
	Strategy string             `toml:"strategy"`
	Backup   bool               `toml:"backup"`
	Files    []symlink.LinkItem `toml:"files"`
}

// HooksConfig defines shell command hooks executed before or after applying configuration.
type HooksConfig struct {
	PreApply  []string `toml:"pre_apply"`
	PostApply []string `toml:"post_apply"`
}

// DefaultConfig returns a sensible starter configuration.
func DefaultConfig() Config {
	return Config{
		Meta: MetaConfig{
			Version:     "1.0",
			Name:        "DeveloperSet Environment",
			Description: "Declarative cross-platform developer environment",
		},
		Folders: FoldersConfig{
			Create: []string{
				"~/Projects/work",
				"~/Projects/personal",
				"~/.config/custom-tools",
			},
		},
		Packages: PackagesConfig{
			Common:  []string{"git", "neovim", "fzf", "ripgrep"},
			Windows: []string{"winget:Git.Git", "choco:fzf"},
			MacOS:   []string{"brew:neovim", "brew:fzf"},
			Linux:   []string{"apt:ripgrep", "pacman:fzf"},
		},
		Dotfiles: DotfilesConfig{
			Strategy: "symlink",
			Backup:   true,
			Files: []symlink.LinkItem{
				{
					Src: "config/zsh/.zshrc",
					Dst: "~/.zshrc",
					OS:  []string{"macos", "linux"},
				},
				{
					Src: "config/git/.gitconfig",
					Dst: "~/.gitconfig",
				},
			},
		},
		Hooks: HooksConfig{
			PostApply: []string{},
		},
	}
}
