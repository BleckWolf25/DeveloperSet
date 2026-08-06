// Copyright (c) 2026 BleckWolf25. Licensed under the MIT License.

// Package folder handles directory tree creation and path resolution.
//
// It provides idempotent directory creation, ensuring paths are verified prior to modification.
package folder

import (
	"fmt"
	"os"

	"github.com/BleckWolf25/DeveloperSet/internal/osutil"
)

// FolderResult tracks the outcome of a directory creation action.
type FolderResult struct {
	Path    string
	Created bool
	Error   error
}

// CreateFolders creates a list of target directory paths idempotently.
func CreateFolders(paths []string, dryRun bool) ([]FolderResult, error) {
	var results []FolderResult

	for _, rawPath := range paths {
		expanded, err := osutil.ExpandPath(rawPath)
		if err != nil {
			results = append(results, FolderResult{Path: rawPath, Error: err})
			continue
		}

		info, err := os.Stat(expanded)
		if err == nil {
			if info.IsDir() {
				results = append(results, FolderResult{Path: expanded, Created: false})
				continue
			}
			results = append(results, FolderResult{Path: expanded, Error: fmt.Errorf("path exists but is not a directory")})
			continue
		}

		if dryRun {
			results = append(results, FolderResult{Path: expanded, Created: true})
			continue
		}

		err = os.MkdirAll(expanded, 0755)
		if err != nil {
			results = append(results, FolderResult{Path: expanded, Error: err})
		} else {
			results = append(results, FolderResult{Path: expanded, Created: true})
		}
	}

	return results, nil
}
