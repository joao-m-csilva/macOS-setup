#!/usr/bin/env bash

ROOT="${ROOT:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"

main () {
    echo ""
    echo "Setting up iTerm2 preferences..."
    configure_iterm2_prefs
    echo "iTerm2 setup completed!"
}

configure_iterm2_prefs () {
    local prefs_dir="${ITERM2_PREFS_DIR:-$ROOT/terminal/iterm2}"

    if [[ ! -f "$prefs_dir/com.googlecode.iterm2.plist" ]]; then
        echo "iTerm2 preferences file not found at $prefs_dir/com.googlecode.iterm2.plist."
        return 1
    fi

    defaults write com.googlecode.iterm2 PrefsCustomFolder -string "$prefs_dir"
    defaults write com.googlecode.iterm2 LoadPrefsFromCustomFolder -bool true
    echo "Configured iTerm2 to load preferences from $prefs_dir."
}

if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    main "$@"
fi
