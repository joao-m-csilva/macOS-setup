#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
TARGET_SCRIPT="$REPO_ROOT/scripts/setup-homebrew.sh"

test_syntax() {
    bash -n "$TARGET_SCRIPT"
    echo "PASS: syntax check"
}

test_configure_brew_shellenv_persists_once() {
    local tmp_home
    tmp_home="$(mktemp -d)"

    local orig_home="$HOME"
    export HOME="$tmp_home"
    export BREW_BIN="/nonexistent/brew"

    source "$TARGET_SCRIPT"
    configure_brew_shellenv > /dev/null 2>&1
    configure_brew_shellenv > /dev/null 2>&1

    local count
    count="$(grep -Fc "brew shellenv" "$tmp_home/.zprofile")"

    export HOME="$orig_home"
    unset BREW_BIN
    rm -rf "$tmp_home"

    if [[ "$count" -ne 1 ]]; then
        echo "FAIL: expected exactly 1 brew shellenv line in .zprofile, found $count"
        exit 1
    fi
    echo "PASS: persists brew shellenv in .zprofile idempotently"
}

main_test() {
    echo "Running tests for setup-homebrew.sh..."
    test_syntax
    test_configure_brew_shellenv_persists_once
    echo "All tests passed for setup-homebrew.sh!"
}

main_test
