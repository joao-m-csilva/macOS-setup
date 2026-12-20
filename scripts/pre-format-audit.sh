#!/usr/bin/env bash

set -euo pipefail

PROJECTS_DIR="${1:-${PROJECTS_DIR:-$HOME/Developer}}"

main () {
    echo "========================================================================="
    echo "                       macOS Pre-Format Audit                            "
    echo "========================================================================="
    echo "Scanning workspace: $PROJECTS_DIR"
    echo ""

    if [[ ! -d "$PROJECTS_DIR" ]]; then
        echo "Directory not found: $PROJECTS_DIR"
        return 1
    fi

    audit_git_repositories "$PROJECTS_DIR"
    audit_env_files "$PROJECTS_DIR"
    audit_sensitive_home_files

    echo "========================================================================="
    echo "Audit finished. Review every item above before wiping macOS."
    echo "========================================================================="
}

audit_git_repositories () {
    local base_dir="$1"
    local dirty_count=0
    local unpushed_count=0
    local non_git_count=0

    echo "--- 1. Git Repositories Status ---"

    for entry in "$base_dir"/*; do
        [[ -d "$entry" ]] || continue
        local name
        name="$(basename "$entry")"

        if [[ ! -d "$entry/.git" ]]; then
            echo "[NO GIT]    $name (not a git repository; back up manually if needed)"
            non_git_count=$((non_git_count + 1))
            continue
        fi

        local status_out
        status_out="$(git -C "$entry" status --porcelain 2>/dev/null || true)"
        if [[ -n "$status_out" ]]; then
            echo "[DIRTY]     $name (has uncommitted or untracked files)"
            dirty_count=$((dirty_count + 1))
        fi

        local upstream
        upstream="$(git -C "$entry" rev-parse --abbrev-ref --symbolic-full-name '@{u}' 2>/dev/null || true)"
        if [[ -z "$upstream" ]]; then
            echo "[NO REMOTE] $name (current branch has no upstream tracking branch)"
            unpushed_count=$((unpushed_count + 1))
        else
            local ahead
            ahead="$(git -C "$entry" rev-list --count "${upstream}..HEAD" 2>/dev/null || echo 0)"
            if [[ "$ahead" -gt 0 ]]; then
                echo "[UNPUSHED]  $name ($ahead commit(s) ahead of $upstream)"
                unpushed_count=$((unpushed_count + 1))
            fi
        fi
    done

    if [[ "$dirty_count" -eq 0 && "$unpushed_count" -eq 0 && "$non_git_count" -eq 0 ]]; then
        echo "All directories under $base_dir are clean and pushed."
    fi
    echo ""
}

audit_env_files () {
    local base_dir="$1"

    echo "--- 2. Local .env Files (Excluded from Git) ---"

    local found=0
    while IFS= read -r env_file; do
        [[ -n "$env_file" ]] || continue
        echo "[ENV]       $env_file"
        found=$((found + 1))
    done < <(find "$base_dir" -maxdepth 4 \( -name ".env" -o -name ".env.local" -o -name ".env.*.local" \) -not -path "*/node_modules/*" -not -path "*/.git/*" 2>/dev/null | sort)

    if [[ "$found" -eq 0 ]]; then
        echo "No .env files found under $base_dir."
    fi
    echo ""
}

audit_sensitive_home_files () {
    echo "--- 3. Sensitive Local Files (Keep Out of Git, Back Up Securely) ---"

    local targets=(
        "$HOME/.ssh/id_ed25519"
        "$HOME/.ssh/id_rsa"
        "$HOME/.aws/credentials"
        "$HOME/.npmrc"
        "$HOME/.pypirc"
        "$HOME/.netrc"
    )

    local found=0
    for file in "${targets[@]}"; do
        if [[ -f "$file" ]]; then
            echo "[SECRET]    $file"
            found=$((found + 1))
        fi
    done

    if [[ "$found" -eq 0 ]]; then
        echo "No tracked sensitive home files found."
    fi
    echo ""
}

if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    main "$@"
fi
