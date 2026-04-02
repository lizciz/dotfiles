#!/usr/bin/env bash
# bootstrap.sh — one-shot setup for a new machine
#
# Usage (after cloning the repo):
#   bash bootstrap.sh
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

printf '=== Dotfiles bootstrap ===\n\n'
printf 'This will apply the dotfiles in this repo to your home directory.\n'
printf 'Existing files will be backed up to ~/.dotfiles-backup/<timestamp>/\n\n'

# Sanity checks
for required in paths.conf common.sh collect.sh apply.sh; do
    [[ -f "$SCRIPT_DIR/$required" ]] || {
        printf 'ERROR: %s not found. Are you running this from inside the dotfiles repo?\n' "$required" >&2
        exit 1
    }
done

# Ensure scripts are executable
chmod +x "$SCRIPT_DIR/collect.sh" "$SCRIPT_DIR/apply.sh" "$SCRIPT_DIR/bootstrap.sh"

# Check for required tools
for tool in cp mv mkdir date; do
    command -v "$tool" &>/dev/null || {
        printf 'ERROR: Required tool not found: %s\n' "$tool" >&2
        exit 1
    }
done

# Prompt for confirmation
read -r -p "Proceed? [y/N] " answer
case "$answer" in
    [yY]|[yY][eE][sS]) ;;
    *) printf 'Aborted.\n'; exit 0 ;;
esac

printf '\n'
"$SCRIPT_DIR/apply.sh"

printf '\n=== Done! ===\n\n'
printf 'Useful commands:\n'
printf '  ./collect.sh   — save changes from this PC into the repo\n'
printf '  ./apply.sh     — apply the repo to this PC\n'
printf '  git add -A && git commit   — commit after collecting\n'
printf '\n'
printf 'Note: if you track ~/.ssh/config, ensure ~/.ssh/ has permissions 700\n'
printf '      and files inside it have permissions 600:\n'
printf '        chmod 700 ~/.ssh && chmod 600 ~/.ssh/config\n'
