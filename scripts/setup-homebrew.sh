#!/usr/bin/env bash

ROOT="${ROOT:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"

main () {
    echo ""
    echo "Installing Homebrew..."

    if ! command -v brew &> /dev/null
    then
        echo "Homebrew not found. Installing..."
        /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    else
        echo "Homebrew already installed."
    fi

    configure_brew_shellenv
    install_brew_packages
}

configure_brew_shellenv () {
    local zprofile="$HOME/.zprofile"
    local brew_bin="${BREW_BIN:-/opt/homebrew/bin/brew}"
    local shellenv_line='eval "$(/opt/homebrew/bin/brew shellenv)"'

    touch "$zprofile"

    # Persist Homebrew PATH for new login shells on freshly formatted Apple Silicon Macs
    if ! grep -Fq "brew shellenv" "$zprofile"; then
        {
            echo ""
            echo "# Homebrew"
            echo "$shellenv_line"
        } >> "$zprofile"
        echo "Added Homebrew shellenv to $zprofile."
    else
        echo "Homebrew shellenv already configured in $zprofile."
    fi

    if [[ -x "$brew_bin" ]]; then
        eval "$("$brew_bin" shellenv)"
    fi
}

install_brew_packages () {
    echo ""
    echo "Installing programs..."

    brew bundle --file="$ROOT/Brewfile"
}

if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    main "$@"
fi

