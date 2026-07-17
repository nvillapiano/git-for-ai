#!/usr/bin/env bash
#
# git-identity.sh — configure directory-based routing for two GitHub accounts
# on this machine. The machine's PRIMARY account is the flat ~/Sites default;
# the other account's repos live in a named subdirectory (~/Sites/nv for
# personal, ~/Sites/onenorth for work) and are routed there via `includeIf`.
#
# Discovers which key file maps to which account by asking GitHub, so it works
# no matter what the keys are named on a given machine. Writes config with
# `git config` (existing settings are preserved). It never moves repos — it
# only reports which ones look misplaced.
#
# Usage:
#   bash git-identity.sh              # prompt once for primary, then remember it
#   bash git-identity.sh personal     # set/replace primary non-interactively
#   bash git-identity.sh work

set -uo pipefail
shopt -s nullglob

# --- account constants (Nick's identities) ---------------------------------
GH_PERSONAL="nvillapiano"
GH_WORK="nvillapiano_allegis"
NAME="Nick Villapiano"
EMAIL_PERSONAL="nickv@illapiano.com"
EMAIL_WORK="nvillapiano@onenorth.com"
SUBDIR_PERSONAL="nv"
SUBDIR_WORK="onenorth"

# --- discover which key authenticates as which account ---------------------
KEY_PERSONAL=""
KEY_WORK=""
for pub in "$HOME"/.ssh/*.pub; do
  key="${pub%.pub}"
  [ -f "$key" ] || continue
  who=$(ssh -T -i "$key" \
          -o IdentitiesOnly=yes -o BatchMode=yes \
          -o ConnectTimeout=5 -o StrictHostKeyChecking=accept-new \
          git@github.com 2>&1 | sed -n 's/^Hi \([^!]*\)!.*/\1/p')
  case "$who" in
    "$GH_PERSONAL") KEY_PERSONAL="$key" ;;
    "$GH_WORK")     KEY_WORK="$key" ;;
  esac
done

if [ -z "$KEY_PERSONAL" ] && [ -z "$KEY_WORK" ]; then
  echo "No SSH key on this machine authenticates to a known GitHub account."
  echo "Generate keys and add them to GitHub first (see README), then re-run."
  echo "Tip: run ./whichkey.sh to see what each key maps to."
  exit 1
fi

# --- determine the primary account -----------------------------------------
# Precedence: explicit arg > saved choice > (single key) > prompt.
PRIMARY="${1:-}"
SAVED="$(git config --global --get gitForAi.primary 2>/dev/null || true)"
[ -z "$PRIMARY" ] && PRIMARY="$SAVED"

if [ -z "$PRIMARY" ]; then
  if [ -n "$KEY_PERSONAL" ] && [ -z "$KEY_WORK" ]; then
    PRIMARY="personal"
  elif [ -z "$KEY_PERSONAL" ] && [ -n "$KEY_WORK" ]; then
    PRIMARY="work"
  elif [ -t 0 ]; then
    echo "Two GitHub accounts have keys on this machine."
    echo "Which is PRIMARY here (the flat ~/Sites default)?"
    select _ in "personal (nvillapiano)" "work (onenorth)"; do
      case "${REPLY:-}" in
        1) PRIMARY="personal"; break ;;
        2) PRIMARY="work"; break ;;
      esac
    done
  else
    echo "Both accounts present but no primary set. Re-run with: git-identity.sh [personal|work]"
    exit 1
  fi
elif [ -n "$SAVED" ] && [ -z "${1:-}" ]; then
  echo "Using saved primary account: $PRIMARY (re-run with 'personal' or 'work' to change)"
fi

if [ "$PRIMARY" != "personal" ] && [ "$PRIMARY" != "work" ]; then
  echo "Invalid primary account: '$PRIMARY' (expected 'personal' or 'work')."
  exit 1
fi

# --- resolve primary/secondary roles ---------------------------------------
if [ "$PRIMARY" = "personal" ]; then
  PRIM_KEY="$KEY_PERSONAL"; PRIM_EMAIL="$EMAIL_PERSONAL"
  SEC="work"; SEC_KEY="$KEY_WORK"; SEC_EMAIL="$EMAIL_WORK"; SEC_SUBDIR="$SUBDIR_WORK"
else
  PRIM_KEY="$KEY_WORK"; PRIM_EMAIL="$EMAIL_WORK"
  SEC="personal"; SEC_KEY="$KEY_PERSONAL"; SEC_EMAIL="$EMAIL_PERSONAL"; SEC_SUBDIR="$SUBDIR_PERSONAL"
fi

if [ -z "$PRIM_KEY" ]; then
  echo "Chosen primary ($PRIMARY) has no key on this machine. Add it first, then re-run."
  exit 1
fi

# --- write config (git config preserves any unrelated settings) ------------
git config --global user.name "$NAME"
git config --global user.email "$PRIM_EMAIL"
git config --global core.sshCommand "ssh -i $PRIM_KEY -o IdentitiesOnly=yes"
git config --global gitForAi.primary "$PRIMARY"

if [ -n "$SEC_KEY" ]; then
  SEC_CONFIG="$HOME/.gitconfig-$SEC_SUBDIR"
  git config --file "$SEC_CONFIG" core.sshCommand "ssh -i $SEC_KEY -o IdentitiesOnly=yes"
  git config --file "$SEC_CONFIG" user.email "$SEC_EMAIL"
  git config --global "includeIf.gitdir:~/Sites/$SEC_SUBDIR/.path" "~/.gitconfig-$SEC_SUBDIR"
  mkdir -p "$HOME/Sites/$SEC_SUBDIR"
fi

echo
echo "✅ git identity configured on this machine:"
echo "   primary (flat ~/Sites):        $PRIMARY  [$(basename "$PRIM_KEY")]"
if [ -n "$SEC_KEY" ]; then
  echo "   secondary (~/Sites/$SEC_SUBDIR/):  $SEC  [$(basename "$SEC_KEY")]"
else
  echo "   (only one account's key present — no directory routing needed)"
fi

# --- report top-level repos that belong under the secondary subdir ---------
if [ -n "$SEC_KEY" ]; then
  echo
  echo "Repos in ~/Sites that look like they belong under ~/Sites/$SEC_SUBDIR/:"
  flagged=0
  for d in "$HOME"/Sites/*/; do
    d="${d%/}"
    base="$(basename "$d")"
    [ "$base" = "$SEC_SUBDIR" ] && continue
    [ -d "$d/.git" ] || continue
    url="$(git -C "$d" remote get-url origin 2>/dev/null || true)"
    [ -n "$url" ] || continue
    owner="$(printf '%s' "$url" | sed -E -e 's#^git@[^:]+:##' -e 's#^https?://[^/]+/##' -e 's#/.*$##')"
    if [ "$owner" = "$GH_PERSONAL" ]; then cat="personal"; else cat="work"; fi
    if [ "$cat" = "$SEC" ]; then
      printf '   move → %-24s (%s)\n' "$base" "$owner"
      flagged=$((flagged + 1))
    fi
  done
  if [ "$flagged" -eq 0 ]; then
    echo "   none — everything at the top level matches the primary account."
  else
    echo
    echo "Move each deliberately:  mv ~/Sites/<repo> ~/Sites/$SEC_SUBDIR/"
    echo "(The script won't move repos for you — that's a manual step on purpose.)"
  fi
fi

echo
echo "Verify any repo with:  git -C <repo> ls-remote origin"
