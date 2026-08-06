// Copyright (c) 2026 BleckWolf25. Licensed under the MIT License.

// Package packagemgr provides cross-platform package manager routing and installation verification.
//
// It parses package specifications across Homebrew, WinGet, Chocolatey, APT, Pacman, and DNF.
package packagemgr

import (
	"fmt"
	"strings"

	"github.com/BleckWolf25/DeveloperSet/internal/osutil"
)

// PackageItem describes a target package specification and its manager router prefix.
type PackageItem struct {
	Name    string
	Manager string
	PkgName string
}

// ParsePackageSpec converts a package string (e.g. "winget:Git.Git" or "neovim") into a PackageItem.
func ParsePackageSpec(raw string) PackageItem {
	parts := strings.SplitN(raw, ":", 2)
	if len(parts) == 2 {
		return PackageItem{
			Name:    raw,
			Manager: strings.ToLower(parts[0]),
			PkgName: parts[1],
		}
	}
	return PackageItem{
		Name:    raw,
		Manager: "default",
		PkgName: raw,
	}
}

// PackageResult tracks the execution state and output of package installation.
type PackageResult struct {
	Package PackageItem
	Status  string
	Output  string
	Error   error
}

// InstallPackages processes package rules for common and OS-specific package targets.
func InstallPackages(commonPkgs []string, osPkgs []string, dryRun bool) ([]PackageResult, error) {
	var results []PackageResult
	allRaw := append([]string{}, commonPkgs...)
	allRaw = append(allRaw, osPkgs...)

	for _, raw := range allRaw {
		item := ParsePackageSpec(raw)

		if osutil.ExecutableExists(item.PkgName) {
			results = append(results, PackageResult{
				Package: item,
				Status:  "already-installed",
			})
			continue
		}

		if dryRun {
			results = append(results, PackageResult{
				Package: item,
				Status:  "would-install",
			})
			continue
		}

		cmdStr, err := buildInstallCmd(item)
		if err != nil {
			results = append(results, PackageResult{
				Package: item,
				Error:   err,
			})
			continue
		}

		out, err := osutil.RunCommand(cmdStr, "")
		if err != nil {
			results = append(results, PackageResult{
				Package: item,
				Output:  out,
				Error:   err,
			})
		} else {
			results = append(results, PackageResult{
				Package: item,
				Status:  "installed",
				Output:  out,
			})
		}
	}

	return results, nil
}

func buildInstallCmd(item PackageItem) (string, error) {
	mgr := item.Manager
	if mgr == "default" {
		switch osutil.CurrentOS() {
		case "macos":
			mgr = "brew"
		case "windows":
			mgr = "winget"
		case "linux":
			if osutil.ExecutableExists("apt-get") {
				mgr = "apt"
			} else if osutil.ExecutableExists("pacman") {
				mgr = "pacman"
			} else if osutil.ExecutableExists("dnf") {
				mgr = "dnf"
			} else {
				return "", fmt.Errorf("unable to detect default package manager for linux")
			}
		}
	}

	switch mgr {
	case "brew":
		return fmt.Sprintf("brew install %s", item.PkgName), nil
	case "winget":
		return fmt.Sprintf("winget install --id %s -e --accept-source-agreements --accept-package-agreements", item.PkgName), nil
	case "choco":
		return fmt.Sprintf("choco install %s -y", item.PkgName), nil
	case "apt":
		return fmt.Sprintf("sudo apt-get update && sudo apt-get install -y %s", item.PkgName), nil
	case "pacman":
		return fmt.Sprintf("sudo pacman -S --noconfirm %s", item.PkgName), nil
	case "dnf":
		return fmt.Sprintf("sudo dnf install -y %s", item.PkgName), nil
	default:
		return "", fmt.Errorf("unsupported package manager: %s", mgr)
	}
}
