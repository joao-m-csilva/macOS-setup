#!/usr/bin/env bash

set -e

PRIVATE_REPO_URL="${1:-${PRIVATE_SETUP_REPO:-}}"
PRIVATE_REPO_DIR="${PRIVATE_SETUP_DIR:-$HOME/Developer/macOS-setup-private}"

main () {
    echo ""
    echo "Setting up private configuration overlay..."

    if [[ -z "$PRIVATE_REPO_URL" ]]; then
        echo "Enter the SSH URL of your private setup repository (leave empty to skip):"
        read -r PRIVATE_REPO_URL
    fi

    if [[ -z "$PRIVATE_REPO_URL" ]]; then
        echo "No private repository URL provided. Skipping private setup."
        return 0
    fi

    sync_private_repo "$PRIVATE_REPO_URL" "$PRIVATE_REPO_DIR"
    run_private_apply "$PRIVATE_REPO_DIR"
}

sync_private_repo () {
    local repo_url="$1"
    local target_dir="$2"

    mkdir -p "$(dirname "$target_dir")"

    if [[ -d "$target_dir/.git" ]]; then
        echo "Updating existing private repository at $target_dir..."
        git -C "$target_dir" pull --rebase
    else
        echo "Cloning private repository into $target_dir..."
        git clone "$repo_url" "$target_dir"
    fi
}

run_private_apply () {
    local target_dir="$1"
    local apply_script="$target_dir/apply.sh"

    if [[ -f "$apply_script" ]]; then
        chmod +x "$apply_script"
        "$apply_script"
    else
        echo "Warning: $apply_script not found. Nothing applied."
        return 1
    fi
}

if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    main "$@"
fi
