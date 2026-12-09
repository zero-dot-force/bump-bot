// Package widgetlib parses widget manifests.
package widgetlib

import (
	"errors"
	"strings"
)

// Manifest is a parsed widget manifest.
type Manifest struct {
	Name    string
	Version string
}

// Parse reads a "name@version" manifest line.
func Parse(s string) (Manifest, error) {
	i := strings.Index(s, "@")
	if i <= 0 || i == len(s)-1 {
		return Manifest{}, errors.New("widgetlib: want name@version")
	}
	return Manifest{Name: s[:i], Version: s[i+1:]}, nil
}
