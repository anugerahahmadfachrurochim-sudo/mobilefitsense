package main

import (
	"bytes"
	"context"
	"encoding/json"
	"fmt"
	"io"
	"net/http"
	"os"
	"os/exec"
	"regexp"
	"strings"
	"time"
)

var originGitHubPattern = regexp.MustCompile(`(?:https?://[^/]+/|git@[^:]+:)([^/]+)/([^/]+?)(?:\.git)?$`)

func githubRepoFromOrigin(repoRoot string) (string, string, error) {
	out, code := runGit(repoRoot, "remote", "get-url", "origin")
	if code != 0 {
		return "", "", fmt.Errorf("tidak dapat membaca remote origin: %s", out)
	}
	m := originGitHubPattern.FindStringSubmatch(strings.TrimSpace(out))
	if m == nil {
		return "", "", fmt.Errorf("remote origin bukan URL GitHub: %s", strings.TrimSpace(out))
	}
	return m[1], m[2], nil
}

func githubTokenForAPI() string {
	for _, key := range []string{"GITHUB_TOKEN", "GH_TOKEN"} {
		if t := strings.TrimSpace(os.Getenv(key)); t != "" {
			return t
		}
	}
	ctx, cancel := context.WithTimeout(context.Background(), 30*time.Second)
	defer cancel()
	cmd := exec.CommandContext(ctx, "git", "credential", "fill")
	cmd.Stdin = strings.NewReader("protocol=https\nhost=github.com\n\n")
	out, err := cmd.Output()
	if err != nil {
		return ""
	}
	for _, line := range strings.Split(string(out), "\n") {
		line = strings.TrimSpace(line)
		if strings.HasPrefix(line, "password=") {
			return strings.TrimPrefix(line, "password=")
		}
	}
	return ""
}

func githubAPIRequest(token, method, url string, payload any) ([]byte, int, error) {
	var body io.Reader
	if payload != nil {
		b, err := json.Marshal(payload)
		if err != nil {
			return nil, 0, err
		}
		body = bytes.NewReader(b)
	}
	req, err := http.NewRequest(method, url, body)
	if err != nil {
		return nil, 0, err
	}
	req.Header.Set("Authorization", "Bearer "+token)
	req.Header.Set("Accept", "application/vnd.github+json")
	req.Header.Set("X-GitHub-Api-Version", "2022-11-28")
	req.Header.Set("User-Agent", "fitsense-version-bump")
	if payload != nil {
		req.Header.Set("Content-Type", "application/json")
	}
	client := &http.Client{Timeout: 15 * time.Second}
	resp, err := client.Do(req)
	if err != nil {
		return nil, 0, err
	}
	defer resp.Body.Close()
	data, err := io.ReadAll(resp.Body)
	if err != nil {
		return nil, resp.StatusCode, err
	}
	return data, resp.StatusCode, nil
}

// syncGitHubDefaultBranch menjaga default branch GitHub selalu sama dengan
// versi rilis penuh (MAJOR.MINOR.PATCH) setiap kali bump dirilis.
//
// Penting: fungsi ini dipanggil SETELAH branch/tag dipush. Karena itu ia tidak
// boleh menggagalkan bump yang sudah terlanjur publish; kegagalan sinkronisasi
// dilaporkan sebagai WARNING dengan instruksi manual.
func syncGitHubDefaultBranch(repoRoot, releaseBranch string) error {
	warn := func(reason string) {
		fmt.Fprintf(os.Stderr, "WARNING: default branch GitHub belum diubah ke '%s': %s\n", releaseBranch, reason)
		fmt.Fprintf(os.Stderr, "WARNING: Atur manual agar default branch = '%s' (Settings > Branches) atau jalankan dengan token admin (GH_ADMIN_TOKEN/GITHUB_TOKEN).\n", releaseBranch)
	}

	owner, repo, err := githubRepoFromOrigin(repoRoot)
	if err != nil {
		warn(err.Error())
		return nil
	}
	token := githubTokenForAPI()
	if token == "" {
		warn("token GitHub tidak ditemukan; set GITHUB_TOKEN/GH_TOKEN atau login git credential helper")
		return nil
	}

	apiURL := "https://api.github.com/repos/" + owner + "/" + repo
	data, status, err := githubAPIRequest(token, "GET", apiURL, nil)
	if err != nil {
		warn(fmt.Sprintf("tidak dapat memeriksa default branch GitHub: %v", err))
		return nil
	}
	if status != http.StatusOK {
		warn(fmt.Sprintf("GET default branch GitHub gagal (HTTP %d): %s", status, strings.TrimSpace(string(data))))
		return nil
	}
	var info struct {
		DefaultBranch string `json:"default_branch"`
	}
	if err := json.Unmarshal(data, &info); err != nil {
		warn(fmt.Sprintf("respons GitHub tidak dapat dibaca: %v", err))
		return nil
	}
	if info.DefaultBranch == releaseBranch {
		fmt.Printf("  Default branch GitHub: sudah '%s'\n", releaseBranch)
		return nil
	}

	data, status, err = githubAPIRequest(token, "PATCH", apiURL, map[string]string{"default_branch": releaseBranch})
	if err != nil {
		warn(fmt.Sprintf("tidak dapat mengubah default branch GitHub: %v", err))
		return nil
	}
	if status != http.StatusOK {
		warn(fmt.Sprintf("PATCH default branch GitHub gagal (HTTP %d): %s", status, strings.TrimSpace(string(data))))
		return nil
	}
	fmt.Printf("  Default branch GitHub: %s -> %s\n", info.DefaultBranch, releaseBranch)
	return nil
}
