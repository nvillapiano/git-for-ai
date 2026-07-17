# Changelog

All notable changes to this workflow system are documented here.
Format follows [Keep a Changelog](https://keepachangelog.com/en/1.0.0/).

---

## [Unreleased]

### Added
- **`git-identity.sh`** — configures directory-based routing for the two GitHub
  accounts on a machine. Discovers which key maps to which account by asking
  GitHub (works regardless of key filenames), prompts once for the machine's
  primary account and remembers it, writes `~/.gitconfig` + the subdirectory
  override via `git config` (existing settings preserved), and reports which
  top-level `~/Sites` repos look misplaced (never moves them).
- **`whichkey.sh`** — prints which GitHub account each `~/.ssh` key
  authenticates as.

### Changed
- **Git identity now routes by directory, not SSH host aliases.** Replaced the
  `github.com-personal` host-alias approach (and per-session `sshstart`/`sshnv`)
  with `includeIf` rules in `~/.gitconfig`. Each machine has a primary account
  flat in `~/Sites` and routes the other account's repos through a named
  subdirectory (`~/Sites/nv/` personal, `~/Sites/onenorth/` work). Clone URLs
  stay the plain `git@github.com:…` copied from GitHub. Updated `claude/CLAUDE.md`
  (now machine-agnostic), `README.md`, and `setup.sh` to match.

## [1.0.0] — 2026-07-14

### Added
- `claude/CLAUDE.md` — global Claude rules covering branching, commits, PRs,
  semver versioning, release criteria, documentation, and GitHub issue practices
- `setup.sh` — symlinks `claude/CLAUDE.md` to `~/.claude/CLAUDE.md` on a new machine
- `.github/workflows/auto-tag.yml` — fires on push to `main`; auto-bumps
  minor version on `feat:` commits, major on `feat!:` / `BREAKING CHANGE`;
  skips `fix:`, `docs:`, `chore:`, etc. Optionally updates `Resources/Info.plist`
  for macOS app projects.
- `.github/workflows/release.example.yml` — starter release workflow template;
  customize the build step and artifact names per project, rename to `release.yml`
- `.github/pull_request_template.md` — standard PR checklist with type, testing,
  and documentation checkboxes
- `.github/ISSUE_TEMPLATE/bug_report.md` — structured bug report template
- `.github/ISSUE_TEMPLATE/feature_request.md` — feature request template
- `.github/ISSUE_TEMPLATE/roadmap.md` — template for larger vision and
  long-horizon improvement ideas
