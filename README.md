# git-for-ai

A Git + GitHub workflow system for AI-assisted development. Built around Claude as the primary coding assistant, with a structured process for branching, commits, PRs, versioning, and releases that travels with you from project to project and machine to machine.

---

## What's in here

| Path | Purpose |
|---|---|
| `claude/CLAUDE.md` | Global Claude rules — symlinked to `~/.claude/CLAUDE.md` by `setup.sh` |
| `setup.sh` | Machine setup — run once on a new machine |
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

1. Generate one key per account and add each `.pub` to the matching GitHub account:

   ```bash
   ssh-keygen -t ed25519 -C "personal" -f ~/.ssh/id_ed25519_nv
   ssh-keygen -t ed25519 -C "onenorth" -f ~/.ssh/id_ed25519_onenorth
   ssh-add --apple-use-keychain ~/.ssh/id_ed25519_nv
   ssh-add --apple-use-keychain ~/.ssh/id_ed25519_onenorth
   ```

   > A given SSH key can live on only one GitHub account — if a key already authenticates as the wrong account, remove it there first.

2. Set the default account in `~/.gitconfig` (onenorth on a work machine) and route `~/Sites/nv/` to personal:

   ```ini
   # ~/.gitconfig
   [user]
   	name = Nick Villapiano
   	email = nvillapiano@onenorth.com
   [core]
   	sshCommand = "ssh -i ~/.ssh/id_ed25519_onenorth -o IdentitiesOnly=yes"
   [includeIf "gitdir:~/Sites/nv/"]
   	path = ~/.gitconfig-nv
   ```

   ```ini
   # ~/.gitconfig-nv
   [core]
   	sshCommand = "ssh -i ~/.ssh/id_ed25519_nv -o IdentitiesOnly=yes"
   [user]
   	email = nickv@illapiano.com
   ```

Personal repos cloned under `~/Sites/nv/` then push as `nvillapiano` automatically; everything else defaults to onenorth. No per-session key loading needed — the keys live in the keychain.

**Verify** which account a repo will push as with `git -C <repo> ls-remote origin` — not `ssh -T git@github.com`, which bypasses git's config and just reports the agent's key.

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
