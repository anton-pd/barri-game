#!/usr/bin/env bash
# Fails when any commit in the given range has a corporate (Guesty) author or committer.
# This repo belongs to the private account anton-pd; the corporate identity must never appear here.
# Usage: check-author-identity.sh <revisions for git log, e.g. BASE..HEAD or HEAD --not <refs>>
set -euo pipefail

PATTERN='guesty|antonleshchenko-des'

bad=$(git log --format='%h%x09author: %an <%ae>%x09committer: %cn <%ce>%x09%s' "$@" \
  | awk -F'\t' -v p="$PATTERN" 'tolower($2 " " $3) ~ p' || true)

if [ -n "$bad" ]; then
  echo "::error title=Corporate identity in commits::These commits have a Guesty author or committer. This repository is private (anton-pd)."
  echo "Commits with a corporate identity:"
  echo "$bad"
  echo
  echo "Fix on your machine:"
  echo "  1. Check the identity:  git config user.name; git config user.email   (must be anton-pd)"
  echo "  2. Last commit only:    git -c user.name=anton-pd -c user.email=anton-pd@users.noreply.github.com commit --amend --no-edit --reset-author"
  echo "  3. Several commits:     git rebase -r <base> --exec 'git -c user.name=anton-pd -c user.email=anton-pd@users.noreply.github.com commit --amend --no-edit --reset-author'"
  echo "  Then: git push --force-with-lease"
  exit 1
fi

echo "OK: no corporate identity in $(git rev-list --count "$@") commit(s)."
