// Copyright (c) 2026 BleckWolf25. Licensed under the MIT License.

// Package cmd provides the Cobra command-line interface commands for DeveloperSet.
//
// It defines top-level flags, subcommand routing, and application initialization.
package cmd

import (
	"fmt"

	"github.com/BleckWolf25/DeveloperSet/cmd/ui"
	"github.com/BleckWolf25/DeveloperSet/internal/config"
	"github.com/BleckWolf25/DeveloperSet/internal/osutil"
	"github.com/spf13/cobra"
)

var checkCmd = &cobra.Command{
	Use:   "check",
	Short: "Validate configuration syntax and inspect system environment health",
	Long:  `Verifies .developerset.toml syntax, checks package manager availability, and inspects OS permissions.`,
	Run: func(cmd *cobra.Command, args []string) {
		ui.PrintBanner()

		fmt.Println(ui.StageHeaderStyle.Render("--- [Environment Diagnostic] ---"))
		fmt.Printf("OS Detected: %s\n", osutil.CurrentOS())
		fmt.Printf("Privilege Level: Elevated=%v\n", osutil.IsElevated())

		fmt.Println(ui.StageHeaderStyle.Render("--- [Package Managers Available] ---"))
		managers := []string{"brew", "winget", "choco", "apt-get", "pacman", "dnf"}
		for _, mgr := range managers {
			if osutil.ExecutableExists(mgr) {
				fmt.Printf("  • %s: %s\n", mgr, ui.SuccessStyle.Render("Found"))
			} else {
				fmt.Printf("  • %s: %s\n", mgr, ui.SubtleStyle.Render("Not Present"))
			}
		}

		fmt.Println(ui.StageHeaderStyle.Render("--- [Config File Validation] ---"))
		cfg, err := config.LoadConfig(cfgFile)
		if err != nil {
			fmt.Println(ui.ErrorStyle.Render(fmt.Sprintf("Config Error: %v", err)))
			return
		}

		fmt.Println(ui.SuccessStyle.Render(fmt.Sprintf("Config Valid! (%s v%s)", cfg.Meta.Name, cfg.Meta.Version)))
		fmt.Printf("  • Folders to create: %d\n", len(cfg.Folders.Create))
		fmt.Printf("  • Common packages: %d\n", len(cfg.Packages.Common))
		fmt.Printf("  • Dotfile rules: %d\n", len(cfg.Dotfiles.Files))
		fmt.Printf("  • Hooks: %d pre / %d post\n", len(cfg.Hooks.PreApply), len(cfg.Hooks.PostApply))
	},
}

func init() {
	RootCmd.AddCommand(checkCmd)
}
