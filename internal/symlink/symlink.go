// Copyright (c) 2026 BleckWolf25. Licensed under the MIT License.

// Package symlink manages dotfile symlinking, timestamped backups, and fallback mechanisms.
//
// It handles cross-platform linking strategies, verifying target targets and falling back
// to Windows Directory Junctions or file copies when elevated permissions are unavailable.
package symlink

import (
	"fmt"
	"io"
	"os"
	"path/filepath"
	"runtime"

	"github.com/BleckWolf25/DeveloperSet/internal/osutil"
)

// LinkItem defines a dotfile linking rule and its target OS filter.
type LinkItem struct {
	Src    string
	Dst    string
	OS     []string
	Backup bool
}

// LinkResult tracks the status, destination, and backup information for a link operation.
type LinkResult struct {
	Src        string
	Dst        string
	Status     string
	BackupPath string
	Error      error
}

// ApplyLinks links dotfiles according to the specified strategy and backup settings.
func ApplyLinks(items []LinkItem, rootDir string, strategy string, backupEnabled bool, dryRun bool) ([]LinkResult, error) {
	var results []LinkResult

	for _, item := range items {
		if !osutil.MatchesOS(item.OS) {
			results = append(results, LinkResult{
				Src:    item.Src,
				Dst:    item.Dst,
				Status: "skipped (OS mismatch)",
			})
			continue
		}

		absSrc := item.Src
		if !filepath.IsAbs(absSrc) {
			absSrc = filepath.Join(rootDir, item.Src)
		}

		expandedDst, err := osutil.ExpandPath(item.Dst)
		if err != nil {
			results = append(results, LinkResult{Src: absSrc, Dst: item.Dst, Error: err})
			continue
		}

		srcInfo, err := os.Stat(absSrc)
		if err != nil {
			results = append(results, LinkResult{Src: absSrc, Dst: expandedDst, Error: fmt.Errorf("source file does not exist: %w", err)})
			continue
		}

		destInfo, err := os.Lstat(expandedDst)
		if err == nil {
			if destInfo.Mode()&os.ModeSymlink != 0 {
				target, err := os.Readlink(expandedDst)
				if err == nil && target == absSrc {
					results = append(results, LinkResult{Src: absSrc, Dst: expandedDst, Status: "up-to-date"})
					continue
				}
			}
		}

		if dryRun {
			results = append(results, LinkResult{Src: absSrc, Dst: expandedDst, Status: "would-link"})
			continue
		}

		if err := osutil.EnsureDirExists(expandedDst); err != nil {
			results = append(results, LinkResult{Src: absSrc, Dst: expandedDst, Error: err})
			continue
		}

		var backupFile string
		if (item.Backup || backupEnabled) && err == nil {
			backupFile, _ = BackupFile(expandedDst)
		}

		if _, err := os.Lstat(expandedDst); err == nil {
			os.Remove(expandedDst)
		}

		if strategy == "copy" {
			err = copyFile(absSrc, expandedDst, srcInfo.Mode())
			status := "copied"
			if err != nil {
				results = append(results, LinkResult{Src: absSrc, Dst: expandedDst, Error: err})
			} else {
				results = append(results, LinkResult{Src: absSrc, Dst: expandedDst, Status: status, BackupPath: backupFile})
			}
			continue
		}

		err = os.Symlink(absSrc, expandedDst)
		if err != nil && runtime.GOOS == "windows" {
			if srcInfo.IsDir() {
				_, cmdErr := osutil.RunCommand(fmt.Sprintf(`cmd /c mklink /J "%s" "%s"`, expandedDst, absSrc), "")
				if cmdErr == nil {
					results = append(results, LinkResult{Src: absSrc, Dst: expandedDst, Status: "linked (junction)", BackupPath: backupFile})
					continue
				}
			}

			err = copyFile(absSrc, expandedDst, srcInfo.Mode())
			if err == nil {
				results = append(results, LinkResult{Src: absSrc, Dst: expandedDst, Status: "copied (symlink fallback)", BackupPath: backupFile})
				continue
			}
		}

		if err != nil {
			results = append(results, LinkResult{Src: absSrc, Dst: expandedDst, Error: err})
		} else {
			results = append(results, LinkResult{Src: absSrc, Dst: expandedDst, Status: "linked", BackupPath: backupFile})
		}
	}

	return results, nil
}

func copyFile(src, dst string, mode os.FileMode) error {
	in, err := os.Open(src)
	if err != nil {
		return err
	}
	defer in.Close()

	out, err := os.OpenFile(dst, os.O_RDWR|os.O_CREATE|os.O_TRUNC, mode)
	if err != nil {
		return err
	}
	defer out.Close()

	_, err = io.Copy(out, in)
	return err
}
