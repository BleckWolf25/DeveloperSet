// Copyright (c) 2026 BleckWolf25. Licensed under the MIT License.

// Package engine orchestrates the environment setup execution pipeline.
//
// It sequences pre-hooks, folder creation, package manager resolution, dotfile linking,
// and post-hooks, while emitting event progress events for UI reporting.
package engine

import (
	"fmt"
	"path/filepath"

	"github.com/BleckWolf25/DeveloperSet/internal/config"
	"github.com/BleckWolf25/DeveloperSet/internal/folder"
	"github.com/BleckWolf25/DeveloperSet/internal/osutil"
	packagemgr "github.com/BleckWolf25/DeveloperSet/internal/package"
	"github.com/BleckWolf25/DeveloperSet/internal/symlink"
)

// PipelineEvent represents progress messages emitted during execution stages.
type PipelineEvent struct {
	Stage   string
	Message string
	Error   error
}

// Engine orchestrates environment setup steps based on parsed configuration.
type Engine struct {
	Config  *config.Config
	RootDir string
	DryRun  bool
	OnEvent func(event PipelineEvent)
}

// NewEngine creates a new pipeline orchestrator instance.
func NewEngine(cfg *config.Config, rootDir string, dryRun bool) *Engine {
	if rootDir == "" {
		rootDir, _ = filepath.Abs(".")
	}
	return &Engine{
		Config:  cfg,
		RootDir: rootDir,
		DryRun:  dryRun,
	}
}

func (e *Engine) emit(stage, msg string, err error) {
	if e.OnEvent != nil {
		e.OnEvent(PipelineEvent{Stage: stage, Message: msg, Error: err})
	}
}

// Run executes all setup stages idempotently.
func (e *Engine) Run() error {
	if len(e.Config.Hooks.PreApply) > 0 {
		e.emit("Hooks", "Executing pre-apply hooks...", nil)
		for _, cmdStr := range e.Config.Hooks.PreApply {
			if e.DryRun {
				e.emit("Hooks", fmt.Sprintf("[Dry-Run] Would run pre-hook: %s", cmdStr), nil)
				continue
			}
			out, err := osutil.RunCommand(cmdStr, e.RootDir)
			if err != nil {
				e.emit("Hooks", fmt.Sprintf("Pre-hook failed: %s", cmdStr), err)
				return fmt.Errorf("pre-apply hook failed (%s): %w", cmdStr, err)
			}
			e.emit("Hooks", fmt.Sprintf("Pre-hook completed: %s\n%s", cmdStr, out), nil)
		}
	}

	if len(e.Config.Folders.Create) > 0 {
		e.emit("Folders", fmt.Sprintf("Processing %d folder rules...", len(e.Config.Folders.Create)), nil)
		results, err := folder.CreateFolders(e.Config.Folders.Create, e.DryRun)
		if err != nil {
			return fmt.Errorf("folder creation failed: %w", err)
		}
		for _, res := range results {
			if res.Error != nil {
				e.emit("Folders", fmt.Sprintf("Failed folder %s: %v", res.Path, res.Error), res.Error)
			} else if res.Created {
				e.emit("Folders", fmt.Sprintf("Created folder: %s", res.Path), nil)
			} else {
				e.emit("Folders", fmt.Sprintf("Directory already exists: %s", res.Path), nil)
			}
		}
	}

	var osPkgs []string
	switch osutil.CurrentOS() {
	case "windows":
		osPkgs = e.Config.Packages.Windows
	case "macos":
		osPkgs = e.Config.Packages.MacOS
	case "linux":
		osPkgs = e.Config.Packages.Linux
	}

	totalPkgs := len(e.Config.Packages.Common) + len(osPkgs)
	if totalPkgs > 0 {
		e.emit("Packages", fmt.Sprintf("Installing/verifying %d packages...", totalPkgs), nil)
		pkgResults, err := packagemgr.InstallPackages(e.Config.Packages.Common, osPkgs, e.DryRun)
		if err != nil {
			return fmt.Errorf("package installation failed: %w", err)
		}
		for _, res := range pkgResults {
			if res.Error != nil {
				e.emit("Packages", fmt.Sprintf("Package install error (%s): %v", res.Package.Name, res.Error), res.Error)
			} else if res.Status == "already-installed" {
				e.emit("Packages", fmt.Sprintf("Package already present: %s", res.Package.Name), nil)
			} else {
				e.emit("Packages", fmt.Sprintf("Installed package: %s", res.Package.Name), nil)
			}
		}
	}

	if len(e.Config.Dotfiles.Files) > 0 {
		e.emit("Dotfiles", fmt.Sprintf("Linking %d dotfiles...", len(e.Config.Dotfiles.Files)), nil)
		linkResults, err := symlink.ApplyLinks(
			e.Config.Dotfiles.Files,
			e.RootDir,
			e.Config.Dotfiles.Strategy,
			e.Config.Dotfiles.Backup,
			e.DryRun,
		)
		if err != nil {
			return fmt.Errorf("dotfile linking failed: %w", err)
		}
		for _, res := range linkResults {
			if res.Error != nil {
				e.emit("Dotfiles", fmt.Sprintf("Dotfile link error (%s -> %s): %v", res.Src, res.Dst, res.Error), res.Error)
			} else {
				e.emit("Dotfiles", fmt.Sprintf("Dotfile [%s]: %s -> %s", res.Status, res.Src, res.Dst), nil)
			}
		}
	}

	if len(e.Config.Hooks.PostApply) > 0 {
		e.emit("Hooks", "Executing post-apply hooks...", nil)
		for _, cmdStr := range e.Config.Hooks.PostApply {
			if e.DryRun {
				e.emit("Hooks", fmt.Sprintf("[Dry-Run] Would run post-hook: %s", cmdStr), nil)
				continue
			}
			out, err := osutil.RunCommand(cmdStr, e.RootDir)
			if err != nil {
				e.emit("Hooks", fmt.Sprintf("Post-hook failed: %s", cmdStr), err)
				return fmt.Errorf("post-apply hook failed (%s): %w", cmdStr, err)
			}
			e.emit("Hooks", fmt.Sprintf("Post-hook completed: %s\n%s", cmdStr, out), nil)
		}
	}

	e.emit("Complete", "Environment setup applied successfully!", nil)
	return nil
}
