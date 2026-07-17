# git-for-ai

A Git + GitHub workflow system for AI-assisted development. Built around Claude as the primary coding assistant, with a structured process for branching, commits, PRs, versioning, and releases that travels with you from project to project and machine to machine.

---

## What's in here

| Path | Purpose |
|---|---|
| `claude/CLAUDE.md` | Global Claude rules — symlinked to `~/.claude/CLAUDE.md` by `setup.sh` |
| `setup.sh` | Machine setup — symlinks the global Claude rules; run once on a new machine |
| `git-identity.sh` | Configures directory-based git routing for the personal + work GitHub accounts |
| `whichkey.sh` | Prints which GitHub account each `~/.ssh` key authenticates as |
| `.github/workflows/auto-tag.yml` | Auto-bumps version and creates a tag on `feat:` / `feat!:` merges |
| `.github/workflows/release.example.yml` | Starter release workflow — customize per project |
| `.github/pull_request_template.md` | Standard PR checklist |
| `.github/ISSUE_TEMPLATE/` | Bug, feature request, and roadmap issue templates |

---

## New machine setup

```bash
git clone git@github.com:nvillapiano/git-for-ai.git ~/Sites/nv/git-for-ai
cd ~/Sites/nv/git-for-ai
bash setup.sh
```

`setup.sh` symlinks `claude/CLAUDE.md` to `~/.claude/CLAUDE.md`. Claude Code picks this up automatically in every project on the machine.

### Git identity (multiple GitHub accounts)

Two GitHub accounts share `github.com` — personal `nvillapiano` and work `nvillapiano_allegis` (onenorth). Routing is done **by directory in git config**, not with SSH host aliases, so clone URLs stay the plain `git@github.com:…` you copy from GitHub.

**The convention.** Each machine has a *primary* account that lives flat in `~/Sites`. The *other* account's repos live in a named subdirectory and are routed there automatically:

| Machine | `~/Sites` (default) | Subdirectory override |
|---|---|---|
| Work machine | onenorth | `~/Sites/nv/` → personal |
| Personal machine | personal | `~/Sites/onenorth/` → work |

**Setup.** Generate one key per account and add each `.pub` to the matching GitHub account (a key can only live on one account — if it authenticates as the wrong one, remove it there first):

```bash
ssh-keygen -t ed25519 -f ~/.ssh/id_ed25519_nv        # personal
ssh-keygen -t ed25519 -f ~/.ssh/id_ed25519_onenorth  # work
ssh-add --apple-use-keychain ~/.ssh/id_ed25519_nv
ssh-add --apple-use-keychain ~/.ssh/id_ed25519_onenorth
```

Then run the setup script — it asks which account is primary on this machine (once; it remembers), figures out which key maps to which account on its own, and writes `~/.gitconfig` + the subdirectory override:

```bash
bash git-identity.sh          # prompts for primary the first time
```

Not sure which key is which? `bash whichkey.sh` prints every key in `~/.ssh` and the GitHub account it authenticates as.

Repos then push as the right account automatically based on which directory they're in — no per-session key loading, the keys live in the keychain. **Verify** any repo with `git -C <repo> ls-remote origin` — not `ssh -T git@github.com`, which bypasses git's config and only reports the agent's key.

### Migrating an existing machine

Machines that used the old `github.com-personal` host-alias scheme convert like this:

1. `bash whichkey.sh` — confirm which key file maps to which account.
2. `bash git-identity.sh` — choose this machine's primary; it writes the new config. (Old host-alias entries in `~/.ssh/config` can be deleted afterward.)
3. `git-identity.sh` prints which top-level `~/Sites` repos belong to the secondary account. Move those into the subdirectory deliberately:
   ```bash
   mv ~/Sites/<repo> ~/Sites/<nv|onenorth>/
   ```
4. Re-point any repo whose remote still uses a host alias back to the plain URL:
   ```bash
   git -C <repo> remote set-url origin git@github.com:<owner>/<repo>.git
   ```

---

## New project setup

### Option A — GitHub Template (recommended)

[Use this repo as a template](https://github.com/nvillapiano/git-for-ai/generate) when creating a new repo. The new repo comes pre-loaded with the `.github/` scaffolding: PR template, issue templates, and the auto-tag workflow.

Delete `claude/`, `setup.sh`, and `package.json` from the new repo if you don't need them — they're only relevant to this repo itself.

### Option B — Copy manually

```bash
cp -r ~/Sites/nv/git-for-ai/.github /path/to/new-project/
```

Rename `release.example.yml` → `release.yml` and customize the build step.

### Per-repo GitHub settings (do once per project)

1. **Branch protection** — Settings → Branches → Add rule for `main`:
   - ✅ Require a pull request before merging
   - ✅ Bypass list: add `github-actions[bot]` (lets auto-tag push version bump commits)

2. **Squash only** — Settings → General → Pull Requests:
   - Uncheck "Allow merge commits" and "Allow rebase merging"
   - ✅ Allow squash merging
   - Default message: "Pull request title and description"

3. **Copilot code review** — Settings → Copilot → Automatic code review → Enable

---

## The `nvillapiano/.github` repo

GitHub applies PR and issue templates from a special repo named `.github` to all repos in your account that don't define their own. That repo is the delivery mechanism; this repo is the source of truth.

When templates here change, copy them to [`nvillapiano/.github`](https://github.com/nvillapiano/.github) to distribute:

```bash
cp .github/pull_request_template.md ~/Sites/nv/.github/
cp -r .github/ISSUE_TEMPLATE ~/Sites/nv/.github/
```

---

## The workflow

### Branching

```
type/slug               feat/search-filter
type/42-slug            fix/42-popup-anchor      ← issue number if one exists
```

Never commit directly to `main`.

### Commits

Follow [Conventional Commits](https://www.conventionalcommits.org/):

| Prefix | Use for |
|---|---|
| `feat:` | New feature (triggers minor release) |
| `feat!:` | Breaking change (triggers major release) |
| `fix:` | Bug fix |
| `docs:` | Documentation only |
| `refactor:` | Code change, no behavior difference |
| `chore:` | Build, tooling, dependencies |
| `ci:` | GitHub Actions / workflow changes |
| `perf:` | Performance improvement |
| `test:` | Tests only |

Commit when a logical unit of work is done — not after every exchange.

### Pull Requests

- One PR per logical change — avoid monolithic branches
- I (Claude) write the PR description; you (Nick) merge
- Squash merge only — one clean commit per PR on `main`

### Releases

| Commit type on `main` | Automatic action |
|---|---|
| `feat:` | Minor bump (1.x.0), tag, release |
| `feat!:` / `BREAKING CHANGE` | Major bump (x.0.0), tag, release |
| `fix:`, `docs:`, `chore:`, etc. | Nothing automatic |

The auto-tag workflow handles detection, version bump, tagging, and push. The release workflow fires on the tag and builds/publishes the artifact.

### Critical patch releases

A `fix:` qualifies for an immediate patch release if any one is true:

1. **Security** — data exposure, unauthorized access, or arbitrary code execution
2. **Data loss** — persisted data (history, preferences) corrupted or deleted
3. **Can't launch** — crash on startup or immediate unresponsiveness
4. **Core feature broken** — primary feature fails for all users, no workaround
5. **Disrupts other apps** — breaks or corrupts another application

**Process:** merge the `fix:` PR → manually bump patch version → run the project's patch release command (e.g. `npm run release:patch`).

---

## Project-level Claude rules

Each project can have its own `.claude/` or root-level `CLAUDE.md` that supplements the global rules with project-specific context — stack, architecture, conventions, known gotchas. The global rules always apply; project rules add on top.

---

## License

MIT
