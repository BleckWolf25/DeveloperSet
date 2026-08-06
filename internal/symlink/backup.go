// Copyright (c) 2026 BleckWolf25. Licensed under the MIT License.

// Package symlink manages dotfile symlinking, timestamped backups, and fallback mechanisms.
package symlink

import (
	"fmt"
	"io"
	"os"
	"time"
)

// BackupFile creates a timestamped backup copy of an existing destination file or link.
func BackupFile(dst string) (string, error) {
	if _, err := os.Lstat(dst); os.IsNotExist(err) {
		return "", nil
	}

	backupPath := fmt.Sprintf("%s.bak.%s", dst, time.Now().Format("20060102-150405"))

	srcFile, err := os.Open(dst)
	if err != nil {
		return "", err
	}
	defer srcFile.Close()

	destFile, err := os.Create(backupPath)
	if err != nil {
		return "", err
	}
	defer destFile.Close()

	_, err = io.Copy(destFile, srcFile)
	if err != nil {
		return "", err
	}

	return backupPath, nil
}
