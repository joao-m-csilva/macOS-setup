#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
TARGET_SCRIPT="$REPO_ROOT/scripts/pre-format-audit.sh"

test_syntax() {
    bash -n "$TARGET_SCRIPT"
    echo "PASS: syntax check"
}

test_detects_dirty_repo_non_git_dir_and_env_file() {
    local tmp_dir
    tmp_dir="$(mktemp -d)"

    mkdir -p "$tmp_dir/non-git-project"
    mkdir -p "$tmp_dir/dirty-repo"
    git -C "$tmp_dir/dirty-repo" init -q
    echo "SECRET=123" > "$tmp_dir/dirty-repo/.env"

    local output
    output="$(HOME="$tmp_dir" "$TARGET_SCRIPT" "$tmp_dir")"

    rm -rf "$tmp_dir"

    if ! grep -Fq "[NO GIT]    non-git-project" <<< "$output"; then
        echo "FAIL: did not flag non-git directory"
        exit 1
    fi
    if ! grep -Fq "[DIRTY]     dirty-repo" <<< "$output"; then
        echo "FAIL: did not flag dirty git repository"
        exit 1
    fi
    if ! grep -Fq "[ENV]" <<< "$output"; then
        echo "FAIL: did not flag .env file"
        exit 1
    fi
    echo "PASS: detects non-git dirs, dirty repos, and .env files"
}

test_missing_directory_returns_error() {
    local exit_code=0
    "$TARGET_SCRIPT" "/nonexistent/audit/path" > /dev/null 2>&1 || exit_code=$?

    if [[ "$exit_code" -eq 0 ]]; then
        echo "FAIL: expected non-zero exit for missing workspace directory"
        exit 1
    fi
    echo "PASS: returns error when workspace directory does not exist"
}

main_test() {
    echo "Running tests for pre-format-audit.sh..."
    test_syntax
    test_detects_dirty_repo_non_git_dir_and_env_file
    test_missing_directory_returns_error
    echo "All tests passed for pre-format-audit.sh!"
}

main_test
