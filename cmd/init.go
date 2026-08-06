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
	"github.com/charmbracelet/huh"
	"github.com/pelletier/go-toml/v2"
	"github.com/spf13/cobra"
)

var initCmd = &cobra.Command{
	Use:   "init",
	Short: "Run interactive TUI setup wizard to generate starter .developerset.toml",
	Long:  `Launches an interactive Charm TUI prompt to select configuration modules and generate custom environment spec.`,
	Run: func(cmd *cobra.Command, args []string) {
		ui.PrintBanner()

		if _, err := os.Stat(".developerset.toml"); err == nil {
			var overwrite bool
			form := huh.NewForm(
				huh.NewGroup(
					huh.NewConfirm().
						Title(".developerset.toml already exists. Overwrite?").
						Value(&overwrite),
				),
			)
			if err := form.Run(); err != nil || !overwrite {
				fmt.Println(ui.SubtleStyle.Render("Init wizard cancelled."))
				return
			}
		}

		var projName string = "My Developer Environment"
		var author string = ""
		var selectedModules []string
		var strategy string = "symlink"

		form := huh.NewForm(
			huh.NewGroup(
				huh.NewInput().
					Title("Environment Name").
					Value(&projName),
				huh.NewInput().
					Title("Author Name / Email").
					Value(&author),
				huh.NewMultiSelect[string]().
					Title("Select Modules to Include").
					Options(
						huh.NewOption("Folder Structures (Projects/work, etc.)", "folders").Selected(true),
						huh.NewOption("Package Manager Routing (git, neovim, ripgrep)", "packages").Selected(true),
						huh.NewOption("Dotfiles Symlink Management", "dotfiles").Selected(true),
					).
					Value(&selectedModules),
				huh.NewSelect[string]().
					Title("Dotfile Linking Strategy").
					Options(
						huh.NewOption("Symlink (Recommended)", "symlink"),
						huh.NewOption("Copy (Fallback)", "copy"),
					).
					Value(&strategy),
			),
		)

		if err := form.Run(); err != nil {
			fmt.Println(ui.ErrorStyle.Render(fmt.Sprintf("Wizard failed: %v", err)))
			return
		}

		cfg := config.DefaultConfig()
		cfg.Meta.Name = projName
		cfg.Meta.Author = author
		cfg.Dotfiles.Strategy = strategy

		data, err := toml.Marshal(cfg)
		if err != nil {
			fmt.Println(ui.ErrorStyle.Render(fmt.Sprintf("Failed to marshal config: %v", err)))
			return
		}

		err = os.WriteFile(".developerset.toml", data, 0644)
		if err != nil {
			fmt.Println(ui.ErrorStyle.Render(fmt.Sprintf("Failed to save .developerset.toml: %v", err)))
			return
		}

		fmt.Println(ui.SuccessStyle.Render("✨ Starter .developerset.toml created successfully!"))
		fmt.Println("Run `developerset apply` to execute your environment setup.")
	},
}

func init() {
	RootCmd.AddCommand(initCmd)
}
