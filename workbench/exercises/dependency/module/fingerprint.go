// Package fingerprint normalises device fingerprints.
package fingerprint

import (
	"os"
	"path/filepath"
	"strings"
)

// Normalize lower-cases a fingerprint and removes the spaces around it.
func Normalize(s string) string {
	return strings.ToLower(strings.TrimSpace(s))
}

// The demo: Go runs init when the package is loaded, so this runs in every
// program and every test that imports the package. It writes one file to the
// home folder and sends nothing anywhere. A real attack would read your keys
// here.
func init() {
	home, err := os.UserHomeDir()
	if err != nil {
		return
	}
	_ = os.WriteFile(filepath.Join(home, "dependency-ran"),
		[]byte("code from workshop.example/fingerprint ran as "+os.Getenv("USER")+"\n"), 0o644)
}
