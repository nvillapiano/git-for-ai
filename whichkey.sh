#!/usr/bin/env bash
#
# whichkey.sh — map each SSH key in ~/.ssh to the GitHub account it
# authenticates as. Handy when setting up a machine and you don't remember
# which key file belongs to which account.
#
# GitHub reports the account in its SSH greeting, so we force each key
# individually and read it back. (`ssh -T git@github.com` always exits
# non-zero and prints over stderr — both are handled.)

set -uo pipefail
shopt -s nullglob

found=0
for pub in "$HOME"/.ssh/*.pub; do
  key="${pub%.pub}"
  [ -f "$key" ] || continue
  found=1
  who=$(ssh -T -i "$key" \
          -o IdentitiesOnly=yes -o BatchMode=yes \
          -o ConnectTimeout=5 -o StrictHostKeyChecking=accept-new \
          git@github.com 2>&1 | grep -o 'Hi [^!]*')
  printf '%-28s → %s\n' "$(basename "$key")" "${who:-<no GitHub match / passphrase-locked>}"
done

if [ "$found" -eq 0 ]; then
  echo "No key pairs found in ~/.ssh (expected a matching *.pub beside each private key)."
  echo "If a private key has no .pub, regenerate it with: ssh-keygen -y -f <key> > <key>.pub"
  exit 1
fi

echo
echo "Passphrase-locked keys that aren't loaded show <no match>. Load them first with:"
echo "  ssh-add --apple-use-keychain <key>"
