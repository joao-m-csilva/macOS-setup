#!/usr/bin/env bash

main () {
    echo ""
    echo "Applying macOS system preferences..."
    configure_keyboard
    configure_dock
    configure_trackpad
    configure_finder
    restart_ui_services
    echo "macOS system preferences applied!"
}

configure_keyboard () {
    # Faster key repeat rates for coding and Vim navigation
    defaults write NSGlobalDomain KeyRepeat -int 2
    defaults write NSGlobalDomain InitialKeyRepeat -int 15

    # Disable smart quotes and dashes that break code snippets
    defaults write NSGlobalDomain NSAutomaticQuoteSubstitutionEnabled -bool false
    defaults write NSGlobalDomain NSAutomaticDashSubstitutionEnabled -bool false
}

configure_dock () {
    defaults write com.apple.dock autohide -bool true
    defaults write com.apple.dock tilesize -int 57
    defaults write com.apple.dock orientation -string "bottom"
}

configure_trackpad () {
    # Enable tap to click and disable natural scrolling
    defaults write com.apple.AppleMultitouchTrackpad Clicking -bool true
    defaults write NSGlobalDomain com.apple.swipescrolldirection -bool false
}

configure_finder () {
    defaults write NSGlobalDomain AppleShowAllExtensions -bool true
    defaults write com.apple.finder ShowPathbar -bool true
    defaults write com.apple.finder ShowStatusBar -bool true
}

restart_ui_services () {
    killall Dock 2>/dev/null || true
    killall Finder 2>/dev/null || true
}

if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    main "$@"
fi
