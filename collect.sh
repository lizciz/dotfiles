#!/usr/bin/env bash
# collect.sh — copy tracked files/dirs from $HOME into the repo mirror
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=common.sh
source "$SCRIPT_DIR/common.sh"

count=0
skipped=0

while IFS= read -r path; do
    src="$HOME/$path"
    dest="$HOME_MIRROR/$path"

    if [[ ! -e "$src" && ! -L "$src" ]]; then
        warn "$src not found on this machine, skipping"
        (( skipped++ )) || true
        continue
    fi

    # Ensure destination parent exists
    mkdir -p "$(dirname "$dest")"

    if [[ -d "$src" && ! -L "$src" ]]; then
        # Remove stale destination so deleted files don't linger in the repo
        rm -rf "$dest"
        cp -rp "$src" "$dest"
    else
        # -P: preserve symlinks as-is; -p: preserve permissions and timestamps
        cp -Pp "$src" "$dest"
    fi

    log "  collected: ~/$path"
    (( count++ )) || true
done < <(read_paths)

log ""
log "Collected $count path(s)${skipped:+, skipped $skipped}."
log "Review changes with: git -C \"$REPO_DIR\" diff --stat"
