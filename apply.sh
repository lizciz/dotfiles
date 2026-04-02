#!/usr/bin/env bash
# apply.sh — copy tracked files/dirs from the repo mirror to $HOME
#            Any existing files/dirs that would be overwritten are backed up first.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=common.sh
source "$SCRIPT_DIR/common.sh"

# Parse flags
no_backup=false
for arg in "$@"; do
    case "$arg" in
        --no-backup) no_backup=true ;;
        -h|--help)
            printf 'Usage: %s [--no-backup]\n\n' "$(basename "$0")"
            printf '  --no-backup  Skip creating backups (useful for automated runs after a dry-run)\n'
            exit 0
            ;;
        *) err "Unknown argument: $arg" ;;
    esac
done

BACKUP_TIMESTAMP="$(date +%Y-%m-%d_%H-%M-%S)"
BACKUP_DIR="$HOME/.dotfiles-backup/$BACKUP_TIMESTAMP"
backup_needed=false

count=0
skipped=0

while IFS= read -r path; do
    src="$HOME_MIRROR/$path"
    dest="$HOME/$path"

    if [[ ! -e "$src" && ! -L "$src" ]]; then
        warn "$src not found in repo, skipping"
        (( skipped++ )) || true
        continue
    fi

    # Back up anything that already exists at the destination
    if [[ -e "$dest" || -L "$dest" ]]; then
        if [[ "$no_backup" == false ]]; then
            backup_path="$BACKUP_DIR/$path"
            mkdir -p "$(dirname "$backup_path")"
            mv "$dest" "$backup_path"
            backup_needed=true
        else
            # Remove without backup
            rm -rf "$dest"
        fi
    fi

    # Ensure destination parent exists (important on a fresh machine)
    mkdir -p "$(dirname "$dest")"

    if [[ -d "$src" && ! -L "$src" ]]; then
        cp -rp "$src" "$dest"
    else
        cp -Pp "$src" "$dest"
    fi

    log "  applied: ~/$path"
    (( count++ )) || true
done < <(read_paths)

log ""
if [[ "$backup_needed" == true ]]; then
    log "Backups saved to: $BACKUP_DIR"
    log "To restore: cp -rp \"$BACKUP_DIR/.\" \"$HOME/\""
fi
log "Applied $count path(s)${skipped:+, skipped $skipped}."
