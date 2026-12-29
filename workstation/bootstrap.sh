#!/bin/bash
# Clones every repo of .gitmodules to its folder, and skips those already there.
#
# They are full clones on purpose. `git submodule update` would leave a .git
# FILE that points to this repo's own .git folder. A sandbox mounts one repo
# only, so git would not work inside it.
set -euo pipefail
cd /repo

setting() { git config -f .gitmodules --get "submodule.$1.$2"; }

# Windows has no executable flag, and its git may write CRLF line endings. The
# sandboxes share these folders, and would show those files as changed.
use_windows_settings() {
  local settings='git config core.fileMode false && git config core.autocrlf input'
  (cd "$1" && eval "$settings" && git submodule --quiet foreach --recursive "$settings")
}

git submodule --quiet init
git config -f .gitmodules --name-only --get-regexp '\.path$' |
  sed -E 's/^submodule\.(.*)\.path$/\1/' |
  while read -r name; do
    path=$(setting "$name" path)
    if [ -d "$path/.git" ]; then
      echo "ok      $path"
    elif [ -e "$path/.git" ]; then
      echo "error   $path was cloned as a submodule. Check that it holds no work, delete the folder, and run this again." >&2
      exit 1
    else
      echo "clone   $path"
      git clone --quiet --recurse-submodules --branch "$(setting "$name" branch)" \
        "$(setting "$name" url)" "$path" </dev/null
      if [ "${HOST_OS:-}" = Windows_NT ]; then
        use_windows_settings "$path" </dev/null
      fi
    fi
  done
