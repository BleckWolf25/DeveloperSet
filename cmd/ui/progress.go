// Copyright (c) 2026 BleckWolf25. Licensed under the MIT License.

// Package ui provides terminal styling, visual indicators, and banner rendering for the CLI.
//
// It uses Lip Gloss to construct styled progress indicators, status checkboxes, stage headers,
// and banner graphics for terminal user interface components.
package ui

import (
	"fmt"

	"github.com/charmbracelet/lipgloss"
)

var (
	TitleStyle = lipgloss.NewStyle().
			Bold(true).
			Foreground(lipgloss.Color("#7D56F4")).
			MarginBottom(1)

	SuccessStyle = lipgloss.NewStyle().
			Bold(true).
			Foreground(lipgloss.Color("#04B575"))

	PendingStyle = lipgloss.NewStyle().
			Foreground(lipgloss.Color("#EE6FF8"))

	ErrorStyle = lipgloss.NewStyle().
			Bold(true).
			Foreground(lipgloss.Color("#FF4672"))

	SubtleStyle = lipgloss.NewStyle().
			Foreground(lipgloss.Color("#626262"))

	StageHeaderStyle = lipgloss.NewStyle().
				Bold(true).
				Foreground(lipgloss.Color("#00D7FF")).
				MarginTop(1)
)

// PrintBanner prints a styled ASCII banner for DeveloperSet.
func PrintBanner() {
	banner := `
  ____                    _                       ____  _   
 |  _ \  _____   _____   | | ___  _ __   ___ _ __/ ___|| |_ 
 | | | |/ _ \ \ / / _ \  | |/ _ \| '_ \ / _ \ '__\___ \| __|
 | |_| |  __/\ V /  __/  | | (_) | |_) |  __/ |   ___) | |_ 
 |____/ \___| \_/ \___|  |_|\___/| .__/ \___|_|  |____/ \__|
                                 |_|                        
  Automate your developer environment with style & power.
`
	fmt.Println(lipgloss.NewStyle().Foreground(lipgloss.Color("#7D56F4")).Render(banner))
}

// FormatStatus returns a styled checkbox or status tag.
func FormatStatus(status string) string {
	switch status {
	case "success", "installed", "created", "linked", "up-to-date":
		return SuccessStyle.Render("[✔] " + status)
	case "pending", "would-install", "would-link":
		return PendingStyle.Render("[⣾] " + status)
	case "skipped":
		return SubtleStyle.Render("[—] " + status)
	default:
		return ErrorStyle.Render("[✘] " + status)
	}
}
