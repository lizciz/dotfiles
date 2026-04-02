#!/usr/bin/env bash
# common.sh — shared variables and helpers; meant to be sourced, not executed

# Resolve repo root from the location of this file
REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
HOME_MIRROR="$REPO_DIR/home"
CONFIG_FILE="$REPO_DIR/paths.conf"

log()  { printf '%s\n' "$*"; }
warn() { printf 'WARNING: %s\n' "$*" >&2; }
err()  { printf 'ERROR: %s\n' "$*" >&2; exit 1; }

# Read paths.conf and print one clean path per line.
# Strips comments, blank lines, and trailing slashes.
read_paths() {
    [[ -f "$CONFIG_FILE" ]] || err "paths.conf not found at $CONFIG_FILE"

    local paths=()
    while IFS= read -r line || [[ -n "$line" ]]; do
        # Strip comments and leading/trailing whitespace
        line="${line%%#*}"
        line="${line#"${line%%[![:space:]]*}"}"
        line="${line%"${line##*[![:space:]]}"}"
        [[ -z "$line" ]] && continue

        # Reject absolute paths
        if [[ "$line" == /* ]]; then
            warn "Absolute path ignored (paths must be relative to \$HOME): $line"
            continue
        fi

        # Strip trailing slash
        line="${line%/}"
        paths+=("$line")
    done < "$CONFIG_FILE"

    # Warn about nested paths (one path is a prefix of another)
    local i j
    for (( i = 0; i < ${#paths[@]}; i++ )); do
        for (( j = 0; j < ${#paths[@]}; j++ )); do
            [[ $i -eq $j ]] && continue
            if [[ "${paths[$j]}" == "${paths[$i]}/"* ]]; then
                warn "Nested paths detected: '${paths[$i]}' contains '${paths[$j]}'. Remove one of them."
            fi
        done
    done

    printf '%s\n' "${paths[@]}"
}
