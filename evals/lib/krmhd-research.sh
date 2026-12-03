#!/usr/bin/env bash
# Sourced, not run. krmhd_repo builds, in the current directory, a plain repo
# (not a lab) that holds files of the public anjor/krmhd-research repo, fetched
# at one pinned commit. Nothing of krmhd-research is stored in labstack: the
# files come over the network on every run, at their paths in that repo, and go
# into one commit with the given date.
#
#   krmhd_repo <full commit SHA> <ISO date> <commit message> <path>...
#
# A failed fetch stops the scaffold, so a run without network fails at once
# instead of grading an empty repo.

krmhd_repo() {
  local sha="$1" date="$2" message="$3"
  shift 3
  local base="https://raw.githubusercontent.com/anjor/krmhd-research/$sha"

  export GIT_AUTHOR_NAME="Anjor Kanekar" GIT_AUTHOR_EMAIL="anjor@physics.example.edu"
  export GIT_COMMITTER_NAME="$GIT_AUTHOR_NAME" GIT_COMMITTER_EMAIL="$GIT_AUTHOR_EMAIL"
  git init -q -b main
  git config user.name "$GIT_AUTHOR_NAME"
  git config user.email "$GIT_AUTHOR_EMAIL"

  local path
  for path in "$@"; do
    mkdir -p "$(dirname "$path")"
    curl -sfL --retry 2 --max-time 30 -o "$path" "$base/$path" || {
      echo "krmhd_repo: could not fetch $path at $sha" >&2
      return 1
    }
  done

  git add -A
  GIT_AUTHOR_DATE="$date" GIT_COMMITTER_DATE="$date" git commit -q -m "$message"
}
