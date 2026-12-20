#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
TARGET_SCRIPT="$REPO_ROOT/scripts/setup-iterm2.sh"

test_syntax() {
    bash -n "$TARGET_SCRIPT"
    echo "PASS: syntax check"
}

test_configure_iterm2_prefs_success() {
    local calls_file
    calls_file="$(mktemp)"

    defaults() {
        echo "$*" >> "$calls_file"
    }

    export ROOT="$REPO_ROOT"
    source "$TARGET_SCRIPT"
    configure_iterm2_prefs > /dev/null 2>&1

    local has_folder=0
    local has_flag=0
    grep -Fq "PrefsCustomFolder -string $REPO_ROOT/terminal/iterm2" "$calls_file" && has_folder=1
    grep -Fq "LoadPrefsFromCustomFolder -bool true" "$calls_file" && has_flag=1

    rm -f "$calls_file"

    if [[ "$has_folder" -ne 1 || "$has_flag" -ne 1 ]]; then
        echo "FAIL: did not write expected iTerm2 defaults keys"
        exit 1
    fi
    echo "PASS: configures iTerm2 custom preferences folder"
}

test_configure_iterm2_prefs_missing_file() {
    local tmp_dir
    tmp_dir="$(mktemp -d)"

    defaults() { :; }

    export ITERM2_PREFS_DIR="$tmp_dir"
    source "$TARGET_SCRIPT"

    local exit_code=0
    configure_iterm2_prefs > /dev/null 2>&1 || exit_code=$?

    unset ITERM2_PREFS_DIR
    rm -rf "$tmp_dir"

    if [[ "$exit_code" -eq 0 ]]; then
        echo "FAIL: expected non-zero exit when plist is missing"
        exit 1
    fi
    echo "PASS: returns error when iTerm2 plist is missing"
}

main_test() {
    echo "Running tests for setup-iterm2.sh..."
    test_syntax
    test_configure_iterm2_prefs_success
    test_configure_iterm2_prefs_missing_file
    echo "All tests passed for setup-iterm2.sh!"
}

main_test
