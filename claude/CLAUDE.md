# Claude Global Rules

## Git Workflow

### Branching
- Never commit directly to `main` — all changes go through a branch + PR
- Branch naming: `type/slug` (e.g. `feat/emoji-browser`, `fix/popup-anchor`, `docs/update-readme`)
- If the branch addresses a known GitHub issue, include the number: `feat/42-emoji-browser`
- Flag good moments to cut a new branch — avoid monolithic branches that bundle unrelated work

### Commits
- Follow [Conventional Commits](https://www.conventionalcommits.org/): `feat:`, `fix:`, `docs:`, `chore:`, `refactor:`, `test:`, `ci:`, `perf:`
- Commit when a logical unit of work is complete — not after every exchange, not for exploratory conversation
- No direct commits to `main`

### Pull Requests
- Always open a PR — never push directly to `main`
- Write a clear description: what changed, why, and any reviewer notes
- Use the repo's PR template (`.github/pull_request_template.md`) when present
- Never merge PRs — create them and leave merging to the user
- Merges use squash strategy — one clean commit per PR on `main`

### Versioning (Semver)
- `fix:` → patch (0.0.x) — no automatic release unless it meets critical patch criteria
- `feat:` → minor (0.x.0) — automatic release on merge to `main`
- `feat!:` or `BREAKING CHANGE:` footer → major (x.0.0) — automatic release on merge to `main`
- Critical patches → patch release via `npm run release:patch` (or project equivalent)

### Releases
- Minor and major releases are triggered automatically on merge to `main` (via `auto-tag.yml`)
- Patch releases are manual — only for issues meeting the critical patch bar (see below)
- Update `CHANGELOG.md` and version files before releasing

### Critical Patch Criteria
A fix qualifies for an immediate patch release outside the normal flow if any of the following apply:
1. **Security** — vulnerability allows data exposure, unauthorized access, or arbitrary code execution
2. **Data loss** — user's persisted data (history, preferences) is corrupted or deleted
3. **Can't launch** — app crashes on startup or becomes immediately unresponsive
4. **Core feature entirely broken** — the primary feature fails for all users with no workaround
5. **Disrupts other apps** — the app's behavior breaks or corrupts another application

Process: fix lands via `fix:` PR merged to `main`, then manually bump the patch version and run the project's release command (e.g. `npm run release:patch`).

### Documentation
- Always check for existing docs (README, CHANGELOG, inline comments) and update them when a change affects them
- Flag opportunities for more robust documentation — ask before creating new doc files
- Update `CHANGELOG.md` for every PR that ships user-facing changes

### GitHub Issues
- Proactively notice bugs, missing features, and roadmap ideas during work — flag them and ask before creating issues
- Especially flag: regression bugs, UX pain points, future features, and architectural improvements
- Use the repo's issue templates when present

## Git identity — multiple GitHub accounts on one machine
Two GitHub accounts share `github.com`: personal `nvillapiano` and work `nvillapiano_allegis` (onenorth).

- **Routing is by directory, via `includeIf` in `~/.gitconfig` — not SSH host aliases.** Host aliases (`git@github.com-personal:…`) break copy/paste of clone URLs, so they are not used.
- Each machine has a **primary** account that lives flat in `~/Sites`; the **other** account's repos live in a named subdirectory (`~/Sites/nv/` for personal, `~/Sites/onenorth/` for work). Which account is primary differs per machine — don't assume. The correct key + commit email is chosen automatically by which directory the repo is in.
- **Remotes always use the plain `git@github.com:…` URL** — clone straight from GitHub, no editing. Keys live in the login keychain, so no per-session key loading is needed to push.
- To check which account a repo will push as, run `git -C <repo> ls-remote origin`. Do **not** rely on `ssh -T git@github.com` — it bypasses git's `core.sshCommand` and only reports whatever key is in the agent, not the directory-based routing.
- If a push is denied for the wrong account, the repo is probably in the wrong directory, or the machine isn't set up for routing yet — flag it and point to `git-for-ai` setup (`git-identity.sh` / `whichkey.sh`), don't guess or hand-edit remotes.
