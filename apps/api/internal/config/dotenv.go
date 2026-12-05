package config

import (
	"bufio"
	"os"
	"path/filepath"
	"strings"
)

// Get reads an env var, falling back to the repo-root .env file (for bare
// `go run`). Quoted values are unwrapped; '&' stays literal.
func Get(key string) string {
	if v := os.Getenv(key); v != "" {
		return v
	}
	f, err := os.Open(findDotEnv())
	if err != nil {
		return ""
	}
	defer f.Close()
	s := bufio.NewScanner(f)
	for s.Scan() {
		line := strings.TrimSpace(s.Text())
		if line == "" || strings.HasPrefix(line, "#") {
			continue
		}
		k, v, ok := strings.Cut(line, "=")
		if !ok || strings.TrimSpace(k) != key {
			continue
		}
		v = strings.TrimSpace(v)
		v = strings.Trim(v, `"'`)
		return v
	}
	return ""
}

// findDotEnv walks up from the working directory to the monorepo root, so the
// API finds the same .env whether it runs from apps/api or the repo root.
func findDotEnv() string {
	dir, err := os.Getwd()
	if err != nil {
		return ".env"
	}
	for {
		candidate := filepath.Join(dir, ".env")
		if _, err := os.Stat(candidate); err == nil {
			return candidate
		}
		parent := filepath.Dir(dir)
		if parent == dir {
			return ".env"
		}
		dir = parent
	}
}
