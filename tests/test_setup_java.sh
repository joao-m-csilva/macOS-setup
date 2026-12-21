#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
TARGET_SCRIPT="$REPO_ROOT/scripts/setup-java.sh"

test_syntax() {
    bash -n "$TARGET_SCRIPT"
    echo "PASS: syntax check"
}

test_option_1_installs_sdkman_lts_and_intellij() {
    local bash_called=0
    local sdkman_called=0
    local lts_called=0
    local intellij_called=0
    local zulu_called=0

    source "$TARGET_SCRIPT"
    BOTH_OPTION=0
    has_installed_jdk() { return 1; }
    bash_install() { bash_called=1; }
    sdkman_install() { sdkman_called=1; }
    sdkman_install_java_lts() { lts_called=1; }
    intellij_install() { intellij_called=1; }
    zulu8_install() { zulu_called=1; }

    main <<< "1" > /dev/null 2>&1

    if [[ "$bash_called" -ne 1 || "$sdkman_called" -ne 1 || "$lts_called" -ne 1 || "$intellij_called" -ne 1 || "$zulu_called" -ne 0 ]]; then
        echo "FAIL: option 1 did not invoke SDKMAN!, LTS JDK, and IntelliJ install functions"
        exit 1
    fi
    echo "PASS: option 1 installs SDKMAN!, LTS JDK, and IntelliJ IDEA"
}

test_option_2_installs_zulu8_and_intellij() {
    local zulu_called=0
    local intellij_called=0
    local sdkman_called=0

    source "$TARGET_SCRIPT"
    BOTH_OPTION=0
    has_installed_jdk() { return 1; }
    zulu8_install() { zulu_called=1; }
    intellij_install() { intellij_called=1; }
    sdkman_install() { sdkman_called=1; }

    main <<< "2" > /dev/null 2>&1

    if [[ "$zulu_called" -ne 1 || "$intellij_called" -ne 1 || "$sdkman_called" -ne 0 ]]; then
        echo "FAIL: option 2 did not invoke zulu8 and IntelliJ install functions"
        exit 1
    fi
    echo "PASS: option 2 installs Zulu JDK 8 and IntelliJ IDEA"
}

test_both_option_invokes_dotnet_sequence() {
    local dotnet_called=0

    source "$TARGET_SCRIPT"
    BOTH_OPTION=1
    has_installed_jdk() { return 1; }
    dotnet_install_sequence() { dotnet_called=1; }

    main <<< "3" > /dev/null 2>&1

    if [[ "$dotnet_called" -ne 1 ]]; then
        echo "FAIL: BOTH_OPTION=1 did not invoke dotnet_install_sequence"
        exit 1
    fi
    echo "PASS: BOTH_OPTION=1 chains into dotnet_install_sequence"
}

test_existing_jdk_still_installs_intellij() {
    local intellij_called=0

    source "$TARGET_SCRIPT"
    BOTH_OPTION=0
    has_installed_jdk() { return 0; }
    intellij_install() { intellij_called=1; }

    main > /dev/null 2>&1

    if [[ "$intellij_called" -ne 1 ]]; then
        echo "FAIL: existing JDK branch did not invoke intellij_install"
        exit 1
    fi
    echo "PASS: existing JDK branch still invokes intellij_install"
}

main_test() {
    echo "Running tests for setup-java.sh..."
    test_syntax
    test_option_1_installs_sdkman_lts_and_intellij
    test_option_2_installs_zulu8_and_intellij
    test_both_option_invokes_dotnet_sequence
    test_existing_jdk_still_installs_intellij
    echo "All tests passed for setup-java.sh!"
}

main_test
