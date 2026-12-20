#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
TARGET_SCRIPT="$REPO_ROOT/scripts/setup-macos.sh"

test_syntax() {
    bash -n "$TARGET_SCRIPT"
    echo "PASS: syntax check"
}

test_applies_expected_defaults() {
    local calls_file
    calls_file="$(mktemp)"

    defaults() {
        echo "defaults $*" >> "$calls_file"
    }
    killall() {
        echo "killall $*" >> "$calls_file"
    }

    source "$TARGET_SCRIPT"
    main > /dev/null 2>&1

    local required_calls=(
        "defaults write NSGlobalDomain KeyRepeat -int 2"
        "defaults write NSGlobalDomain InitialKeyRepeat -int 15"
        "defaults write com.apple.dock autohide -bool true"
        "defaults write com.apple.dock tilesize -int 57"
        "defaults write com.apple.AppleMultitouchTrackpad Clicking -bool true"
        "defaults write NSGlobalDomain com.apple.swipescrolldirection -bool false"
        "defaults write NSGlobalDomain AppleShowAllExtensions -bool true"
        "killall Dock"
        "killall Finder"
    )

    for expected in "${required_calls[@]}"; do
        if ! grep -Fq "$expected" "$calls_file"; then
            echo "FAIL: missing expected command '$expected'"
            rm -f "$calls_file"
            exit 1
        fi
    done

    rm -f "$calls_file"
    echo "PASS: applies keyboard, dock, trackpad, and finder defaults"
}

main_test() {
    echo "Running tests for setup-macos.sh..."
    test_syntax
    test_applies_expected_defaults
    echo "All tests passed for setup-macos.sh!"
}

main_test
