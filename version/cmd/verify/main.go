package main

import (
	"encoding/json"
	"flag"
	"fmt"
	"os"
	"os/exec"
	"path/filepath"
	"regexp"
	"strings"
)

type VersionData struct {
	Name           string `json:"name"`
	Package        string `json:"package"`
	VersionScheme  string `json:"versionScheme"`
	Major          int    `json:"major"`
	Minor          int    `json:"minor"`
	Patch          int    `json:"patch"`
	Build          int    `json:"build"`
	Version        string `json:"version"`
	FullVersion    string `json:"fullVersion"`
	FlutterVersion string `json:"flutterVersion"`
	Branch         string `json:"branch"`
	GitTag         string `json:"gitTag"`
	UpdatedAt      string `json:"updatedAt"`
}

func normalizeArgs(args []string) []string {
	out := make([]string, 0, len(args))
	for _, a := range args {
		if strings.HasPrefix(a, "-") && !strings.HasPrefix(a, "--") {
			lower := strings.ToLower(a)
			switch lower {
			case "-tag":
				a = "-tag"
			case "-checkgit":
				a = "-check-git"
			}
		} else if strings.HasPrefix(a, "--") {
			lower := strings.ToLower(a)
			switch lower {
			case "--tag":
				a = "-tag"
			case "--checkgit", "--check-git":
				a = "-check-git"
			}
		}
		out = append(out, a)
	}
	return out
}

func findRepoRoot() (string, error) {
	exePath, err := os.Executable()
	if err == nil {
		dir := filepath.Dir(exePath)
		if _, err := os.Stat(filepath.Join(dir, "version.json")); err == nil {
			return filepath.Dir(dir), nil
		}
	}
	cwd, err := os.Getwd()
	if err != nil {
		return "", err
	}
	if _, err := os.Stat(filepath.Join(cwd, "version", "version.json")); err == nil {
		return cwd, nil
	}
	if _, err := os.Stat(filepath.Join(cwd, "version.json")); err == nil {
		return filepath.Dir(cwd), nil
	}
	return cwd, nil
}

func firstMatch(text, pattern string) string {
	re := regexp.MustCompile("(?m)" + pattern)
	m := re.FindStringSubmatch(text)
	if len(m) > 1 {
		return m[1]
	}
	return ""
}

func runGit(repoRoot string, args ...string) (string, int) {
	cmd := exec.Command("git", append([]string{"-C", repoRoot}, args...)...)
	out, err := cmd.Output()
	if err != nil {
		if ee, ok := err.(*exec.ExitError); ok {
			return strings.TrimSpace(string(out)), ee.ExitCode()
		}
		return "", 1
	}
	return strings.TrimSpace(string(out)), 0
}

func main() {
	fs := flag.NewFlagSet("verify", flag.ExitOnError)
	tagFlag := fs.String("tag", "", "Tag rilis yang diverifikasi, contoh: v2.0.0")
	checkGit := fs.Bool("check-git", false, "Verifikasi Git: tag annotated, commit tag dan HEAD termasuk dalam branch rilis X.Y.Z")
	_ = fs.Parse(normalizeArgs(os.Args[1:]))

	repoRoot, err := findRepoRoot()
	if err != nil {
		fmt.Fprintf(os.Stderr, "ERROR: gagal menentukan root repo: %v\n", err)
		os.Exit(1)
	}

	var errs []string
	addErr := func(msg string) { errs = append(errs, msg) }

	readRepoText := func(rel string) string {
		b, err := os.ReadFile(filepath.Join(repoRoot, rel))
		if err != nil {
			addErr(fmt.Sprintf("File tidak ditemukan: %s", rel))
			return ""
		}
		return string(b)
	}

	// 1. version/version.json
	vJsonText := readRepoText(filepath.Join("version", "version.json"))
	if vJsonText == "" {
		for _, e := range errs {
			fmt.Fprintln(os.Stderr, "ERROR:", e)
		}
		os.Exit(1)
	}
	var rawMap map[string]any
	if err := json.Unmarshal([]byte(vJsonText), &rawMap); err != nil {
		fmt.Fprintf(os.Stderr, "ERROR: version/version.json bukan JSON yang valid: %v\n", err)
		os.Exit(1)
	}
	for _, field := range []string{"major", "minor", "patch", "build", "version", "fullVersion", "flutterVersion", "branch", "gitTag"} {
		if _, ok := rawMap[field]; !ok || rawMap[field] == nil {
			addErr(fmt.Sprintf("version/version.json tidak memiliki field '%s'.", field))
		}
	}

	var data VersionData
	_ = json.Unmarshal([]byte(vJsonText), &data)

	version := fmt.Sprintf("%d.%d.%d", data.Major, data.Minor, data.Patch)
	full := fmt.Sprintf("%s+%d", version, data.Build)
	expectedTag := "v" + version

	if data.Build < 1 {
		addErr(fmt.Sprintf("version/version.json: build number harus >= 1 (sekarang %d).", data.Build))
	}
	if data.Version != version {
		addErr(fmt.Sprintf("version/version.json: 'version' bernilai '%s', seharusnya '%s'.", data.Version, version))
	}
	if data.FullVersion != full {
		addErr(fmt.Sprintf("version/version.json: 'fullVersion' bernilai '%s', seharusnya '%s'.", data.FullVersion, full))
	}
	if data.FlutterVersion != full {
		addErr(fmt.Sprintf("version/version.json: 'flutterVersion' bernilai '%s', seharusnya '%s'.", data.FlutterVersion, full))
	}
	if data.Branch != version {
		addErr(fmt.Sprintf("version/version.json: 'branch' bernilai '%s', seharusnya '%s' (branch rilis mengikuti versi X.Y.Z).", data.Branch, version))
	}
	if data.GitTag != expectedTag {
		addErr(fmt.Sprintf("version/version.json: 'gitTag' bernilai '%s', seharusnya '%s'.", data.GitTag, expectedTag))
	}

	// 2. pubspec.yaml
	pubspec := readRepoText("pubspec.yaml")
	pubVersion := firstMatch(pubspec, `^version:\s*(\S+)\s*$`)
	if pubVersion != full {
		addErr(fmt.Sprintf("pubspec.yaml: version bernilai '%s', seharusnya '%s'.", pubVersion, full))
	}

	// 3. VERSION.md
	versionMd := readRepoText("VERSION.md")
	mdVersion := firstMatch(versionMd, `^\| Versi \| \*\*([^*]+)\*\* \|`)
	mdBranch := firstMatch(versionMd, "^\\| Branch \\| `([^`]+)` \\|")
	mdTag := firstMatch(versionMd, "^\\| Tag Git \\| `([^`]+)` \\|")
	if mdVersion != full {
		addErr(fmt.Sprintf("VERSION.md: baris '| Versi |' bernilai '%s', seharusnya '%s'.", mdVersion, full))
	}
	if mdBranch != version {
		addErr(fmt.Sprintf("VERSION.md: baris '| Branch |' bernilai '%s', seharusnya '%s'.", mdBranch, version))
	}
	if mdTag != expectedTag {
		addErr(fmt.Sprintf("VERSION.md: baris '| Tag Git |' bernilai '%s', seharusnya '%s'.", mdTag, expectedTag))
	}
	if !strings.Contains(versionMd, "version: "+full) {
		addErr(fmt.Sprintf("VERSION.md: tidak menemukan 'version: %s' pada baris sumber versi.", full))
	}
	if !strings.Contains(versionMd, "| Mobile (`mobilefitsense`) | "+full+" |") {
		addErr(fmt.Sprintf("VERSION.md: baris kompatibilitas mobile bukan '%s'.", full))
	}
	if !strings.Contains(versionMd, "| "+full+" |") {
		addErr(fmt.Sprintf("VERSION.md: riwayat versi tidak memuat baris untuk '%s'.", full))
	}

	// 4. version/README.md
	readme := readRepoText(filepath.Join("version", "README.md"))
	readmeChecks := []struct {
		pattern  string
		expected string
		label    string
	}{
		{`^\| MAJOR \| \*\*(\d+)\*\* \|`, fmt.Sprintf("%d", data.Major), "MAJOR"},
		{`^\| MINOR \| \*\*(\d+)\*\* \|`, fmt.Sprintf("%d", data.Minor), "MINOR"},
		{`^\| PATCH \| \*\*(\d+)\*\* \|`, fmt.Sprintf("%d", data.Patch), "PATCH"},
		{`^\| BUILD \| \*\*(\d+)\*\* \|`, fmt.Sprintf("%d", data.Build), "BUILD"},
		{`^\| Versi lengkap \| \*\*([^*]+)\*\* \|`, full, "Versi lengkap"},
	}
	for _, c := range readmeChecks {
		val := firstMatch(readme, c.pattern)
		if val != c.expected {
			addErr(fmt.Sprintf("version/README.md: baris '| %s |' bernilai '%s', seharusnya '%s'.", c.label, val, c.expected))
		}
	}
	if !strings.Contains(readme, "| "+full+" |") {
		addErr(fmt.Sprintf("version/README.md: riwayat versi tidak memuat baris untuk '%s'.", full))
	}

	// 5. Dart app version targets
	vEsc := regexp.QuoteMeta(version)
	dartTargets := []struct {
		path    string
		pattern string
	}{
		{"lib/features/personalization/screens/settings/help/help_about_screen.dart", `static const _appVersion = '` + vEsc + `'`},
		{"lib/features/personalization/screens/settings/licenses_screen.dart", `static const appVersion = '` + vEsc + `'`},
		{"lib/features/personalization/screens/settings/help/support/support_form.dart", `appVersion: '` + vEsc + `'`},
		{"lib/features/personalization/screens/settings/help/support/technical/technical_issue_screen.dart", `\$\{l10n\.supportAppVersion\}: ` + vEsc + `'`},
		{"lib/features/wear/screens/wear_settings_pages.dart", `l10n\.wearSettingsAppVersion, '` + vEsc + `'`},
	}
	for _, t := range dartTargets {
		txt := readRepoText(filepath.FromSlash(t.path))
		if txt != "" {
			re := regexp.MustCompile(t.pattern)
			if !re.MatchString(txt) {
				addErr(fmt.Sprintf("%s: versi tampilan '%s' tidak ditemukan.", t.path, version))
			}
		}
	}

	// 6. Git verification
	if *tagFlag != "" {
		if *tagFlag != expectedTag {
			addErr(fmt.Sprintf("Tag '%s' tidak sesuai dengan versi di version.json ('%s').", *tagFlag, expectedTag))
		}
		if *checkGit {
			if _, err := exec.LookPath("git"); err != nil {
				addErr("Git tidak ditemukan di PATH; verifikasi Git tidak dapat dijalankan.")
			} else {
				inside, code := runGit(repoRoot, "rev-parse", "--is-inside-work-tree")
				if code != 0 || inside != "true" {
					addErr(fmt.Sprintf("Bukan repositori Git: %s", repoRoot))
				} else {
					tagType, code := runGit(repoRoot, "cat-file", "-t", "refs/tags/"+*tagFlag)
					tagCommit := ""
					if code != 0 || tagType != "tag" {
						addErr(fmt.Sprintf("Tag '%s' tidak ditemukan atau bukan annotated tag (buat dengan 'git tag -a').", *tagFlag))
					} else {
						tagCommit, code = runGit(repoRoot, "rev-parse", *tagFlag+"^{commit}")
						if code != 0 || tagCommit == "" {
							addErr(fmt.Sprintf("Tidak dapat membaca commit dari tag '%s'.", *tagFlag))
						}
					}

					checkedRefs := 0
					branchContainsHead := false
					branchContainsTag := false
					for _, candidate := range []string{"refs/heads/" + version, "refs/remotes/origin/" + version} {
						sha, c := runGit(repoRoot, "rev-parse", "--verify", "--quiet", candidate)
						if c != 0 || sha == "" {
							continue
						}
						checkedRefs++
						if !branchContainsHead {
							_, hc := runGit(repoRoot, "merge-base", "--is-ancestor", "HEAD", candidate)
							if hc == 0 {
								branchContainsHead = true
							}
						}
						if tagCommit != "" && !branchContainsTag {
							_, tc := runGit(repoRoot, "merge-base", "--is-ancestor", tagCommit, candidate)
							if tc == 0 {
								branchContainsTag = true
							}
						}
					}
					if checkedRefs == 0 {
						addErr(fmt.Sprintf("Branch rilis '%s' tidak ditemukan (lokal maupun origin).", version))
					} else {
						if !branchContainsHead {
							addErr(fmt.Sprintf("Commit HEAD tidak termasuk dalam branch rilis '%s' (lokal maupun origin).", version))
						}
						if tagCommit != "" && !branchContainsTag {
							addErr(fmt.Sprintf("Commit tag '%s' (%s) tidak termasuk dalam branch rilis '%s' (lokal maupun origin).", *tagFlag, tagCommit, version))
						}
					}
				}
			}
		}
	}

	if len(errs) > 0 {
		fmt.Fprintln(os.Stderr, "")
		fmt.Fprintln(os.Stderr, "Verifikasi versioning GAGAL:")
		for _, e := range errs {
			fmt.Fprintln(os.Stderr, "  -", e)
		}
		os.Exit(1)
	}

	fmt.Printf("OK: versi %s | branch rilis %s | tag %s\n", full, version, expectedTag)
	if *tagFlag != "" {
		suffix := ""
		if *checkGit {
			suffix = ", commit, dan branch rilis"
		}
		fmt.Printf("OK: tag %s cocok dengan versi%s\n", *tagFlag, suffix)
	}
}
