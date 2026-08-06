// Copyright (c) 2026 BleckWolf25. Licensed under the MIT License.

// Package cmd provides the Cobra command-line interface commands for DeveloperSet.
//
// It defines top-level flags, subcommand routing, and application initialization.
package cmd

import (
	"fmt"
	"os"

	"github.com/BleckWolf25/DeveloperSet/cmd/ui"
	"github.com/spf13/cobra"
)

var (
	cfgFile string
	dryRun  bool
	verbose bool
)

// RootCmd is the base Cobra command executed when no subcommands are specified.
var RootCmd = &cobra.Command{
	Use:   "developerset",
	Short: "Declarative, cross-platform developer environment manager",
	Long: ui.TitleStyle.Render("DeveloperSet") + "\n" +
		"A modern, robust, compiled CLI for managing dotfiles, directory structures,\n" +
		"packages, and developer setups across Windows, macOS, and Linux.",
	Run: func(cmd *cobra.Command, args []string) {
		ui.PrintBanner()
		_ = cmd.Help()
	},
}

// Execute initializes and dispatches the root CLI command tree.
func Execute() {
	if err := RootCmd.Execute(); err != nil {
		fmt.Println(ui.ErrorStyle.Render("Error: ") + err.Error())
		os.Exit(1)
	}
}

func init() {
	RootCmd.PersistentFlags().StringVarP(&cfgFile, "config", "c", ".developerset.toml", "config file path (default is .developerset.toml)")
	RootCmd.PersistentFlags().BoolVarP(&dryRun, "dry-run", "d", false, "simulate actions without modifying the system")
	RootCmd.PersistentFlags().BoolVarP(&verbose, "verbose", "v", false, "enable detailed diagnostic output")
}
