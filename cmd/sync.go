// Copyright (c) 2026 BleckWolf25. Licensed under the MIT License.

// Package cmd provides the Cobra command-line interface commands for DeveloperSet.
//
// It defines top-level flags, subcommand routing, and application initialization.
package cmd

import (
	"fmt"
	"os"

	"github.com/BleckWolf25/DeveloperSet/cmd/ui"
	"github.com/BleckWolf25/DeveloperSet/internal/osutil"
	"github.com/spf13/cobra"
)

var syncCmd = &cobra.Command{
	Use:   "sync",
	Short: "Pull latest git repository changes and re-apply setup",
	Long:  `Executes 'git pull' in the workspace directory and runs 'developerset apply'.`,
	Run: func(cmd *cobra.Command, args []string) {
		ui.PrintBanner()

		fmt.Println(ui.StageHeaderStyle.Render("--- [Git Sync] ---"))
		fmt.Println(ui.SubtleStyle.Render("Pulling latest dotfiles & configuration changes..."))

		out, err := osutil.RunCommand("git pull --rebase", "")
		if err != nil {
			fmt.Println(ui.ErrorStyle.Render(fmt.Sprintf("Git pull failed: %v\nOutput: %s", err, out)))
			os.Exit(1)
		}

		fmt.Println(ui.SuccessStyle.Render("Git pull output:") + "\n" + out)

		applyCmd.Run(cmd, args)
	},
}

func init() {
	RootCmd.AddCommand(syncCmd)
}
