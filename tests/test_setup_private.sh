#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
TARGET_SCRIPT="$REPO_ROOT/scripts/setup-private.sh"

test_syntax() {
    bash -n "$TARGET_SCRIPT"
    echo "PASS: syntax check"
}

test_skips_when_url_empty() {
    local sync_called=0
    local apply_called=0

    source "$TARGET_SCRIPT"
    PRIVATE_REPO_URL=""
    sync_private_repo() { sync_called=1; }
    run_private_apply() { apply_called=1; }

    main <<< "" > /dev/null 2>&1

    if [[ "$sync_called" -ne 0 || "$apply_called" -ne 0 ]]; then
        echo "FAIL: should skip sync and apply when URL is empty"
        exit 1
    fi
    echo "PASS: skips private setup when repository URL is empty"
}

test_clones_and_executes_apply_script() {
    local tmp_dir
    tmp_dir="$(mktemp -d)"

    local marker="$tmp_dir/applied"
    local repo_dir="$tmp_dir/private-repo"

    source "$TARGET_SCRIPT"
    git() {
        if [[ "$1" == "clone" ]]; then
            mkdir -p "$3/.git"
            cat > "$3/apply.sh" <<EOF
#!/usr/bin/env bash
touch "$marker"
EOF
            return 0
        fi
        return 1
    }

    PRIVATE_REPO_URL="git@github.com:example/private.git"
    PRIVATE_REPO_DIR="$repo_dir"
    main > /dev/null 2>&1

    local applied=0
    [[ -f "$marker" ]] && applied=1
    rm -rf "$tmp_dir"

    if [[ "$applied" -ne 1 ]]; then
        echo "FAIL: apply.sh was not executed after cloning private repo"
        exit 1
    fi
    echo "PASS: clones private repo and runs apply.sh"
}

test_missing_apply_script_returns_error() {
    local tmp_dir
    tmp_dir="$(mktemp -d)"

    source "$TARGET_SCRIPT"
    local exit_code=0
    run_private_apply "$tmp_dir" > /dev/null 2>&1 || exit_code=$?

    rm -rf "$tmp_dir"

    if [[ "$exit_code" -eq 0 ]]; then
        echo "FAIL: expected non-zero exit when apply.sh is missing"
        exit 1
    fi
    echo "PASS: returns error when apply.sh is missing"
}

main_test() {
    echo "Running tests for setup-private.sh..."
    test_syntax
    test_skips_when_url_empty
    test_clones_and_executes_apply_script
    test_missing_apply_script_returns_error
    echo "All tests passed for setup-private.sh!"
}

main_test
