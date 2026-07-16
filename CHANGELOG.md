# Changelog

All notable changes to this workflow system are documented here.
Format follows [Keep a Changelog](https://keepachangelog.com/en/1.0.0/).

---

## [Unreleased]

### Changed
- **Git identity now routes by directory, not SSH host aliases.** Replaced the
  `github.com-personal` host-alias approach (and per-session `sshstart`/`sshnv`)
  with `includeIf` rules in `~/.gitconfig`: personal repos under `~/Sites/nv/`
  use the personal key/email, everything else defaults to onenorth. Clone URLs
  stay the plain `git@github.com:…` copied from GitHub. Updated `claude/CLAUDE.md`,
  `README.md`, and `setup.sh` to match.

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
