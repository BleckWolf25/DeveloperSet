// Copyright (c) 2026 BleckWolf25. Licensed under the MIT License.

// Package config handles loading, parsing, template rendering, and validation of .developerset.toml.
//
// It defines the declarative schema data structures representing folders, packages, dotfiles,
// and execution hooks across platforms.
package config

import (
	"bytes"
	"os"
	"text/template"

	"github.com/BleckWolf25/DeveloperSet/internal/osutil"
)

// TemplateContext holds variables accessible inside text templates.
type TemplateContext struct {
	HomeDir string
	OS      string
	Env     map[string]string
}

// NewTemplateContext creates a populated context for template execution.
func NewTemplateContext() (*TemplateContext, error) {
	home, err := os.UserHomeDir()
	if err != nil {
		return nil, err
	}

	envMap := make(map[string]string)
	for _, env := range os.Environ() {
		for i := 0; i < len(env); i++ {
			if env[i] == '=' {
				envMap[env[:i]] = env[i+1:]
				break
			}
		}
	}

	return &TemplateContext{
		HomeDir: home,
		OS:      osutil.CurrentOS(),
		Env:     envMap,
	}, nil
}

// RenderTemplate parses and executes a template string with the given context.
func RenderTemplate(tmplStr string, ctx *TemplateContext) (string, error) {
	tmpl, err := template.New("config").Parse(tmplStr)
	if err != nil {
		return "", err
	}

	var buf bytes.Buffer
	if err := tmpl.Execute(&buf, ctx); err != nil {
		return "", err
	}

	return buf.String(), nil
}
