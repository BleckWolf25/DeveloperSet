// Copyright (c) 2026 BleckWolf25. Licensed under the MIT License.

// Package cmd provides the Cobra command-line interface commands for DeveloperSet.
//
// It defines top-level flags, subcommand routing, and application initialization.
package cmd

import (
	"fmt"
	"os"

	"github.com/BleckWolf25/DeveloperSet/cmd/ui"
	"github.com/BleckWolf25/DeveloperSet/internal/config"
	"github.com/BleckWolf25/DeveloperSet/internal/engine"
	"github.com/spf13/cobra"
)

var applyCmd = &cobra.Command{
	Use:   "apply",
	Short: "Apply declarative configuration to setup developer environment",
	Long:  `Parses .developerset.toml and idempotently creates folders, installs packages, links dotfiles, and runs hooks.`,
	Run: func(cmd *cobra.Command, args []string) {
		ui.PrintBanner()

		if dryRun {
			fmt.Println(ui.PendingStyle.Render("=== DRY-RUN MODE ACTIVATED ==="))
		}

		fmt.Printf("Loading configuration from: %s\n", cfgFile)
		cfg, err := config.LoadConfig(cfgFile)
		if err != nil {
			fmt.Println(ui.ErrorStyle.Render(fmt.Sprintf("Failed to load config: %v", err)))
			os.Exit(1)
		}

		eng := engine.NewEngine(cfg, "", dryRun)
		var currentStage string
		eng.OnEvent = func(event engine.PipelineEvent) {
			if event.Stage != currentStage {
				currentStage = event.Stage
				fmt.Println(ui.StageHeaderStyle.Render(fmt.Sprintf("--- [%s] ---", currentStage)))
			}

			if event.Error != nil {
				fmt.Println(ui.ErrorStyle.Render("  [✘] ") + event.Message)
			} else {
				fmt.Println(ui.SubtleStyle.Render("  • ") + event.Message)
			}
		}

		if err := eng.Run(); err != nil {
			fmt.Println(ui.ErrorStyle.Render(fmt.Sprintf("\nApply failed: %v", err)))
			os.Exit(1)
		}

		fmt.Println(ui.SuccessStyle.Render("\n✨ Setup completed successfully!"))
	},
}

func init() {
	RootCmd.AddCommand(applyCmd)
}
