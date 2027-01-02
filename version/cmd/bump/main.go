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
	"time"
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

type BranchState struct {
	ReleaseBranch       string
	OriginalBranch      string
	OriginalHead        string
	Switched            bool
	CreatedLocal        bool
	ExistingLocalOldSha string
}

func normalizeArgs(args []string) []string {
	out := make([]string, 0, len(args))
	for _, a := range args {
		if strings.HasPrefix(a, "-") {
			trimmed := strings.TrimLeft(a, "-")
			lower := strings.ToLower(trimmed)
			switch lower {
			case "part":
				a = "-part"
			case "message":
				a = "-message"
			case "dryrun", "dry-run":
				a = "-dry-run"
			case "skiptests", "skip-tests":
				a = "-skip-tests"
			case "nocommit", "no-commit":
				a = "-no-commit"
			case "nopush", "no-push":
				a = "-no-push"
			case "notag", "no-tag":
				a = "-no-tag"
			case "allowdirty", "allow-dirty":
				a = "-allow-dirty"
			}
		}
		out = append(out, a)
	}
	return out
}

func findPaths() (repoRoot string, versionDir string, err error) {
	exePath, err := os.Executable()
	if err == nil {
		dir := filepath.Dir(exePath)
		if _, err := os.Stat(filepath.Join(dir, "version.json")); err == nil {
			return filepath.Dir(dir), dir, nil
		}
	}
	cwd, err := os.Getwd()
	if err != nil {
		return "", "", err
	}
	if _, err := os.Stat(filepath.Join(cwd, "version", "version.json")); err == nil {
		return cwd, filepath.Join(cwd, "version"), nil
	}
	if _, err := os.Stat(filepath.Join(cwd, "version.json")); err == nil {
		return filepath.Dir(cwd), cwd, nil
	}
	return "", "", fmt.Errorf("version/version.json tidak ditemukan dari %s", cwd)
}

func runCmd(dir, name string, args ...string) (string, int) {
	cmd := exec.Command(name, args...)
	cmd.Dir = dir
	out, err := cmd.CombinedOutput()
	if err != nil {
		if ee, ok := err.(*exec.ExitError); ok {
			return strings.TrimSpace(string(out)), ee.ExitCode()
		}
		return err.Error(), 1
	}
	return strings.TrimSpace(string(out)), 0
}

func runCmdLive(dir, name string, args ...string) error {
	cmd := exec.Command(name, args...)
	cmd.Dir = dir
	cmd.Stdout = os.Stdout
	cmd.Stderr = os.Stderr
	return cmd.Run()
}

func runGit(repoRoot string, args ...string) (string, int) {
	return runCmd(repoRoot, "git", args...)
}

func setRegex(text, pattern, replacement, label string) (string, error) {
	re := regexp.MustCompile("(?m)" + pattern)
	if !re.MatchString(text) {
		return "", fmt.Errorf("pola untuk '%s' tidak ditemukan (format dokumen mungkin berubah)", label)
	}
	return re.ReplaceAllStringFunc(text, func(_ string) string { return replacement }), nil
}

func addHistoryRow(text, row string) (string, error) {
	re := regexp.MustCompile(`(?m)^(\| Versi \| Jenis \| Perubahan \|[ \t]*\r?\n\|[^\r\n]*\|[ \t]*\r?\n)`)
	loc := re.FindStringIndex(text)
	if loc == nil {
		return "", fmt.Errorf("tabel riwayat versi (| Versi | Jenis | Perubahan |) tidak ditemukan")
	}
	nl := "\n"
	if strings.Contains(text, "\r\n") {
		nl = "\r\n"
	}
	return text[:loc[1]] + row + nl + text[loc[1]:], nil
}

func invokeVerify(versionDir, expectedTag string) error {
	verifyExe := filepath.Join(versionDir, "verify.exe")
	if _, err := os.Stat(verifyExe); err != nil {
		return fmt.Errorf("file tidak ditemukan: %s", verifyExe)
	}
	var args []string
	if expectedTag != "" {
		args = []string{"-tag", expectedTag, "-check-git"}
	}
	return runCmdLive(filepath.Dir(versionDir), verifyExe, args...)
}

func initReleaseBranch(repoRoot, releaseBranch, currentBranch, originalHead string) (*BranchState, error) {
	st := &BranchState{
		ReleaseBranch:  releaseBranch,
		OriginalBranch: currentBranch,
		OriginalHead:   originalHead,
	}
	if currentBranch == releaseBranch {
		fmt.Printf("  Branch rilis: sudah berada di branch '%s'\n", releaseBranch)
		return st, nil
	}

	if _, code := runGit(repoRoot, "remote", "get-url", "origin"); code == 0 {
		out, code := runGit(repoRoot, "ls-remote", "--heads", "origin", "refs/heads/"+releaseBranch)
		if code != 0 {
			return nil, fmt.Errorf("tidak dapat memeriksa branch remote '%s': %s", releaseBranch, out)
		}
		if out != "" {
			if out, code := runGit(repoRoot, "fetch", "--no-tags", "origin", fmt.Sprintf("+refs/heads/%s:refs/remotes/origin/%s", releaseBranch, releaseBranch)); code != 0 {
				return nil, fmt.Errorf("gagal mengambil branch remote '%s': %s", releaseBranch, out)
			}
			if _, code := runGit(repoRoot, "merge-base", "--is-ancestor", "refs/remotes/origin/"+releaseBranch, originalHead); code != 0 {
				return nil, fmt.Errorf("branch rilis '%s' sudah ada di origin dan memiliki commit yang tidak ada di HEAD", releaseBranch)
			}
		}
	}

	localSha, code := runGit(repoRoot, "rev-parse", "--verify", "--quiet", "refs/heads/"+releaseBranch)
	if code == 0 && localSha != "" {
		if _, code := runGit(repoRoot, "merge-base", "--is-ancestor", "refs/heads/"+releaseBranch, originalHead); code != 0 {
			return nil, fmt.Errorf("branch lokal '%s' sudah ada dan memiliki commit yang tidak ada di HEAD", releaseBranch)
		}
		if localSha != originalHead {
			if out, code := runGit(repoRoot, "branch", "-f", releaseBranch, originalHead); code != 0 {
				return nil, fmt.Errorf("gagal memindahkan branch '%s' ke HEAD: %s", releaseBranch, out)
			}
			st.ExistingLocalOldSha = localSha
		}
		if out, code := runGit(repoRoot, "switch", releaseBranch); code != 0 {
			return nil, fmt.Errorf("gagal berpindah ke branch '%s': %s", releaseBranch, out)
		}
	} else {
		if out, code := runGit(repoRoot, "switch", "-c", releaseBranch, "--no-track"); code != 0 {
			return nil, fmt.Errorf("gagal membuat branch '%s': %s", releaseBranch, out)
		}
		st.CreatedLocal = true
	}

	st.Switched = true
	fmt.Printf("  Branch rilis: pindah dari '%s' ke '%s'\n", currentBranch, releaseBranch)
	return st, nil
}

func undoBranchPrep(repoRoot string, st *BranchState) {
	if st == nil || !st.Switched {
		return
	}
	if st.OriginalBranch != "" {
		runGit(repoRoot, "switch", st.OriginalBranch)
	} else {
		runGit(repoRoot, "switch", "--detach", st.OriginalHead)
	}
	if st.CreatedLocal {
		runGit(repoRoot, "branch", "-D", st.ReleaseBranch)
	} else if st.ExistingLocalOldSha != "" {
		runGit(repoRoot, "branch", "-f", st.ReleaseBranch, st.ExistingLocalOldSha)
	}
}

func die(err error) {
	fmt.Fprintf(os.Stderr, "ERROR: %v\n", err)
	os.Exit(1)
}

func main() {
	fs := flag.NewFlagSet("bump", flag.ExitOnError)
	partFlag := fs.String("part", "", "Jenis kenaikan versi: major, minor, atau patch")
	msgFlag := fs.String("message", "", "Deskripsi perubahan untuk baris riwayat versi")
	dryRun := fs.Bool("dry-run", false, "Tampilkan rencana perubahan tanpa menulis file, test, atau git")
	skipTests := fs.Bool("skip-tests", false, "Lewati flutter analyze dan flutter test")
	noCommit := fs.Bool("no-commit", false, "Update file saja tanpa branch/commit/push/tag")
	noPush := fs.Bool("no-push", false, "Commit dan tag lokal saja tanpa push")
	noTag := fs.Bool("no-tag", false, "Jangan buat atau push tag Git")
	allowDirty := fs.Bool("allow-dirty", false, "Izinkan berjalan walau working tree tidak bersih")
	_ = fs.Parse(normalizeArgs(os.Args[1:]))

	part := strings.ToLower(strings.TrimSpace(*partFlag))
	if part == "" && fs.NArg() > 0 {
		part = strings.ToLower(strings.TrimSpace(fs.Arg(0)))
	}
	if part != "major" && part != "minor" && part != "patch" {
		die(fmt.Errorf("gunakan -part major|minor|patch"))
	}

	repoRoot, versionDir, err := findPaths()
	if err != nil {
		die(err)
	}

	var modifiedFiles []string
	readText := func(rel string) string {
		b, err := os.ReadFile(filepath.Join(repoRoot, rel))
		if err != nil {
			die(fmt.Errorf("file tidak ditemukan: %s", rel))
		}
		return string(b)
	}
	writeText := func(rel, content string) {
		if !*dryRun {
			if err := os.WriteFile(filepath.Join(repoRoot, rel), []byte(content), 0644); err != nil {
				die(err)
			}
		}
		for _, f := range modifiedFiles {
			if f == rel {
				return
			}
		}
		modifiedFiles = append(modifiedFiles, rel)
	}

	isGit := false
	if _, err := exec.LookPath("git"); err == nil {
		if out, code := runGit(repoRoot, "rev-parse", "--is-inside-work-tree"); code == 0 && out == "true" {
			isGit = true
		}
	}

	var vData VersionData
	if err := json.Unmarshal([]byte(readText(filepath.Join("version", "version.json"))), &vData); err != nil {
		die(err)
	}

	oldVersion := fmt.Sprintf("%d.%d.%d", vData.Major, vData.Minor, vData.Patch)
	oldFull := fmt.Sprintf("%s+%d", oldVersion, vData.Build)

	newMajor, newMinor, newPatch := vData.Major, vData.Minor, vData.Patch
	switch part {
	case "major":
		newMajor++
		newMinor = 0
		newPatch = 0
	case "minor":
		newMinor++
		newPatch = 0
	case "patch":
		newPatch++
	}
	newBuild := vData.Build + 1
	newVersion := fmt.Sprintf("%d.%d.%d", newMajor, newMinor, newPatch)
	newFull := fmt.Sprintf("%s+%d", newVersion, newBuild)
	tag := "v" + newVersion
	partLabel := strings.ToUpper(part)

	msg := strings.TrimSpace(*msgFlag)
	if msg == "" {
		msg = "Rilis " + newFull
	}
	historyMsg := strings.ReplaceAll(strings.ReplaceAll(strings.ReplaceAll(msg, "\r\n", " "), "\n", " "), "|", `\|`)
	releaseBranch := newVersion

	fmt.Println("")
	fmt.Println("FitSense Mobile - version bump")
	fmt.Printf("  Jenis        : %s\n", partLabel)
	fmt.Printf("  Sebelum      : %s\n", oldFull)
	fmt.Printf("  Sesudah      : %s\n", newFull)
	fmt.Printf("  Branch rilis : %s\n", releaseBranch)
	fmt.Printf("  Tag Git      : %s\n", tag)
	fmt.Printf("  Riwayat      : %s\n", msg)
	if *dryRun {
		fmt.Println("  Mode         : DryRun (tidak menulis file, tidak test, tidak git)")
	}
	fmt.Println("")

	var currentBranch, originalHead string
	if isGit {
		if existing, code := runGit(repoRoot, "tag", "--list", tag); code == 0 && existing != "" {
			die(fmt.Errorf("tag Git %s sudah ada", tag))
		}
		if !*dryRun && !*allowDirty {
			if dirty, _ := runGit(repoRoot, "status", "--porcelain"); dirty != "" {
				die(fmt.Errorf("working tree tidak bersih; commit/stash dulu atau pakai -allow-dirty\n%s", dirty))
			}
		}
		currentBranch, _ = runGit(repoRoot, "branch", "--show-current")
		originalHead, _ = runGit(repoRoot, "rev-parse", "HEAD")
		if !*dryRun && !*noCommit && !*noTag && !*noPush {
			if rTag, code := runGit(repoRoot, "ls-remote", "--tags", "origin", "refs/tags/"+tag); code == 0 && rTag != "" {
				die(fmt.Errorf("tag Git %s sudah ada di origin", tag))
			}
		}
	}

	if !*dryRun {
		fmt.Println("Memeriksa konsistensi versioning saat ini...")
		if err := invokeVerify(versionDir, ""); err != nil {
			die(fmt.Errorf("verifikasi versioning awal gagal: %w", err))
		}
	}

	var branchPrep *BranchState
	if isGit && !*dryRun && !*noCommit {
		branchPrep, err = initReleaseBranch(repoRoot, releaseBranch, currentBranch, originalHead)
		if err != nil {
			die(err)
		}
	} else if isGit && currentBranch != "" {
		fmt.Printf("  Branch rilis : %s (belum dipindah/dibuat; branch aktif '%s')\n", releaseBranch, currentBranch)
	}

	// Update version/version.json
	vData.Major = newMajor
	vData.Minor = newMinor
	vData.Patch = newPatch
	vData.Build = newBuild
	vData.Version = newVersion
	vData.FullVersion = newFull
	vData.FlutterVersion = newFull
	vData.Branch = releaseBranch
	vData.GitTag = tag
	vData.UpdatedAt = time.Now().Format("2006-01-02")
	jsonBytes, err := json.MarshalIndent(vData, "", "  ")
	if err != nil {
		die(err)
	}
	writeText(filepath.Join("version", "version.json"), string(jsonBytes)+"\n")

	// Update pubspec.yaml
	pubspec, err := setRegex(readText("pubspec.yaml"), `^version:[ \t]*[^\r\n]+`, "version: "+newFull, "version di pubspec.yaml")
	if err != nil {
		die(err)
	}
	writeText("pubspec.yaml", pubspec)

	// Update VERSION.md
	vMd := readText("VERSION.md")
	for _, r := range []struct{ p, rep, lbl string }{
		{`^\| Versi \| \*\*[^*\r\n]+\*\* \|`, "| Versi | **" + newFull + "** |", "Versi di VERSION.md"},
		{"^\\| Branch \\| `[^`\\r\\n]+` \\|", "| Branch | `" + releaseBranch + "` |", "Branch di VERSION.md"},
		{"^\\| Tag Git \\| `[^`\\r\\n]+` \\|", "| Tag Git | `" + tag + "` |", "Tag Git di VERSION.md"},
		{`^\| Sumber versi di kode \|[^\r\n]*`, "| Sumber versi di kode | `pubspec.yaml` → `version: " + newFull + "` |", "Sumber versi di VERSION.md"},
		{`^\| Mobile \(` + "`mobilefitsense`" + `\) \|[^\r\n]*`, "| Mobile (`mobilefitsense`) | " + newFull + " | Klien untuk Android & Wear OS |", "Kompatibilitas mobile di VERSION.md"},
	} {
		vMd, err = setRegex(vMd, r.p, r.rep, r.lbl)
		if err != nil {
			die(err)
		}
	}
	vMd, err = addHistoryRow(vMd, fmt.Sprintf("| %s | %s | %s |", newFull, partLabel, historyMsg))
	if err != nil {
		die(err)
	}
	writeText("VERSION.md", vMd)

	// Update version/README.md
	readme := readText(filepath.Join("version", "README.md"))
	for _, r := range []struct{ p, rep, lbl string }{
		{`^\| MAJOR \| \*\*\d+\*\* \|`, fmt.Sprintf("| MAJOR | **%d** |", newMajor), "MAJOR di version/README.md"},
		{`^\| MINOR \| \*\*\d+\*\* \|`, fmt.Sprintf("| MINOR | **%d** |", newMinor), "MINOR di version/README.md"},
		{`^\| PATCH \| \*\*\d+\*\* \|`, fmt.Sprintf("| PATCH | **%d** |", newPatch), "PATCH di version/README.md"},
		{`^\| BUILD \| \*\*\d+\*\* \|`, fmt.Sprintf("| BUILD | **%d** |", newBuild), "BUILD di version/README.md"},
		{`^\| Versi lengkap \|[^\r\n]*`, fmt.Sprintf("| Versi lengkap | **%s** | Ditulis di `pubspec.yaml` → `version: %s` |", newFull, newFull), "Versi lengkap di version/README.md"},
	} {
		readme, err = setRegex(readme, r.p, r.rep, r.lbl)
		if err != nil {
			die(err)
		}
	}
	readme, err = addHistoryRow(readme, fmt.Sprintf("| %s | %s | %s |", newFull, partLabel, historyMsg))
	if err != nil {
		die(err)
	}
	writeText(filepath.Join("version", "README.md"), readme)

	// Update MAJOR.md, MINOR.md, PATCH.md
	nextMajor := fmt.Sprintf("%d.0.0+%d", newMajor+1, newBuild+1)
	nextMinor := fmt.Sprintf("%d.%d.0+%d", newMajor, newMinor+1, newBuild+1)
	nextPatch := fmt.Sprintf("%d.%d.%d+%d", newMajor, newMinor, newPatch+1, newBuild+1)

	updatePartDoc := func(file, label string, val int, next string) {
		rel := filepath.Join("version", file)
		txt := readText(rel)
		txt, err = setRegex(txt, fmt.Sprintf(`^\| %s \| \*\*\d+\*\* \|`, label), fmt.Sprintf("| %s | **%d** |", label, val), label+" di "+file)
		if err != nil {
			die(err)
		}
		txt, err = setRegex(txt, "^\\| Contoh versi \\| `[^`\\r\\n]+` \\|", "| Contoh versi | `"+newFull+"` |", "Contoh versi di "+file)
		if err != nil {
			die(err)
		}
		txt, err = setRegex(txt, `^\| Jika naik \|[^\r\n]*`, "| Jika naik | `"+newFull+"` → `"+next+"` |", "Jika naik di "+file)
		if err != nil {
			die(err)
		}
		writeText(rel, txt)
	}
	updatePartDoc("MAJOR.md", "MAJOR", newMajor, nextMajor)
	updatePartDoc("MINOR.md", "MINOR", newMinor, nextMinor)
	updatePartDoc("PATCH.md", "PATCH", newPatch, nextPatch)

	// Update Dart UI files
	oldEsc := regexp.QuoteMeta(oldVersion)
	dartTargets := []struct{ path, pattern string }{
		{"lib/features/personalization/screens/settings/help/help_about_screen.dart", `(static const _appVersion = ')` + oldEsc + `(')`},
		{"lib/features/personalization/screens/settings/licenses_screen.dart", `(static const appVersion = ')` + oldEsc + `(')`},
		{"lib/features/personalization/screens/settings/help/support/support_form.dart", `(appVersion: ')` + oldEsc + `(')`},
		{"lib/features/personalization/screens/settings/help/support/technical/technical_issue_screen.dart", `(\$\{l10n\.supportAppVersion\}: )` + oldEsc + `(')`},
		{"lib/features/wear/screens/wear_settings_pages.dart", `(l10n\.wearSettingsAppVersion, ')` + oldEsc + `(')`},
	}
	for _, t := range dartTargets {
		rel := filepath.FromSlash(t.path)
		txt := readText(rel)
		re := regexp.MustCompile(t.pattern)
		matches := re.FindAllString(txt, -1)
		if len(matches) == 0 {
			die(fmt.Errorf("versi %s tidak ditemukan di %s", oldVersion, t.path))
		}
		txt = re.ReplaceAllString(txt, "${1}"+newVersion+"${2}")
		writeText(rel, txt)
		fmt.Printf("  update %s (%d occurrence(s))\n", t.path, len(matches))
	}

	if *dryRun {
		fmt.Println("\nDryRun selesai. File yang akan diubah:")
		for _, f := range modifiedFiles {
			fmt.Println("  -", f)
		}
		return
	}

	if !*skipTests {
		fmt.Println("\nMenjalankan flutter analyze...")
		if err := runCmdLive(repoRoot, "flutter", "analyze"); err != nil {
			if isGit {
				runGit(repoRoot, append([]string{"checkout", "--"}, modifiedFiles...)...)
				undoBranchPrep(repoRoot, branchPrep)
			}
			die(fmt.Errorf("flutter analyze gagal: %w", err))
		}
		fmt.Println("Menjalankan flutter test...")
		if err := runCmdLive(repoRoot, "flutter", "test"); err != nil {
			if isGit {
				runGit(repoRoot, append([]string{"checkout", "--"}, modifiedFiles...)...)
				undoBranchPrep(repoRoot, branchPrep)
			}
			die(fmt.Errorf("flutter test gagal: %w", err))
		}
	}

	if isGit && !*noCommit {
		committed := false
		tagCreated := false
		rollback := func(err error) {
			if tagCreated {
				runGit(repoRoot, "tag", "-d", tag)
			}
			if committed {
				runGit(repoRoot, "reset", "--hard", branchPrep.OriginalHead)
			} else {
				runGit(repoRoot, append([]string{"checkout", "--"}, modifiedFiles...)...)
			}
			undoBranchPrep(repoRoot, branchPrep)
			die(err)
		}

		if out, code := runGit(repoRoot, append([]string{"add", "--"}, modifiedFiles...)...); code != 0 {
			rollback(fmt.Errorf("git add gagal: %s", out))
		}
		if out, code := runGit(repoRoot, "commit", "-m", fmt.Sprintf("chore(release): %s (%s)", newFull, partLabel)); code != 0 {
			rollback(fmt.Errorf("git commit gagal: %s", out))
		}
		committed = true

		if !*noTag {
			if out, code := runGit(repoRoot, "tag", "-a", tag, "-m", "Release "+newFull); code != 0 {
				rollback(fmt.Errorf("git tag %s gagal: %s", tag, out))
			}
			tagCreated = true
		}

		fmt.Println("\nMemverifikasi versi, branch rilis, dan tag...")
		expectedTag := ""
		if tagCreated {
			expectedTag = tag
		}
		if err := invokeVerify(versionDir, expectedTag); err != nil {
			rollback(err)
		}

		if !*noPush {
			if out, code := runGit(repoRoot, "push", "-u", "origin", releaseBranch); code != 0 {
				die(fmt.Errorf("git push branch %s gagal: %s", releaseBranch, out))
			}
			if tagCreated {
				if out, code := runGit(repoRoot, "push", "origin", tag); code != 0 {
					die(fmt.Errorf("git push tag %s gagal: %s", tag, out))
				}
			}
			if err := syncGitHubDefaultBranch(repoRoot, releaseBranch); err != nil {
				die(err)
			}
		} else {
			fmt.Printf("NoPush: branch '%s' dan tag '%s' hanya dibuat lokal.\n", releaseBranch, tag)
		}
	}

	fmt.Printf("\nSelesai: %s -> %s (branch rilis %s, tag %s)\n", oldFull, newFull, releaseBranch, tag)
}
