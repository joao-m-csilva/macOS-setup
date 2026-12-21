#!/usr/bin/env bash

ROOT="${ROOT:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
BOTH_OPTION="${BOTH_OPTION:-0}"

main() {

    cat << "EOF"
         _                    ____       _
        | | __ ___   ____ _  / ___|  ___| |_ _   _ _ __
     _  | |/ _` \ \ / / _` | \___ \ / _ \ __| | | | '_ \
    | |_| | (_| |\ V / (_| |  ___) |  __/ |_| |_| | |_) |
     \___/ \__,_| \_/ \__,_| |____/ \___|\__|\__,_| .__/
                                                |_|

EOF

    if ! has_installed_jdk
    then
        echo "No JDK version detected."
        java_install
    else
        echo "JDK is already installed."
        if /usr/libexec/java_home -V &> /dev/null; then
            echo "System JDKs:"
            /usr/libexec/java_home -V
        fi
        if [[ -d "$HOME/.sdkman/candidates/java/current" ]]; then
            echo "SDKMAN! active JDK:"
            ls -l "$HOME/.sdkman/candidates/java/current"
        fi
        intellij_install
    fi

    if [[ "$BOTH_OPTION" == "1" ]]
    then
        dotnet_install_sequence
    fi
}

has_installed_jdk() {
    /usr/libexec/java_home -V &> /dev/null || [[ -d "$HOME/.sdkman/candidates/java/current" ]]
}

java_install() {
    while true
    do
        echo "Select your Java setup option:"
        echo "1. SDKMAN! + Latest LTS JDK + IntelliJ IDEA (Recommended)"
        echo "2. Legacy JDK 8 (zulu@8) + IntelliJ IDEA"
        echo "3. Skip Java installation"
        read -r USER_OPTION

        case "$USER_OPTION" in
            1)
                echo "Setting up SDKMAN!, latest LTS JDK, and IntelliJ IDEA..."
                bash_install
                sdkman_install
                sdkman_install_java_lts
                intellij_install
                break
                ;;
            2)
                echo "Setting up Legacy JDK 8 (zulu@8) and IntelliJ IDEA..."
                zulu8_install
                intellij_install
                break
                ;;
            3)
                echo "Skipping Java installation."
                break
                ;;
            *)
                echo "Type only 1, 2, or 3:"
                ;;
        esac
    done
}

bash_install() {
    if [[ ! -x "/opt/homebrew/bin/bash" ]]
    then
        brew install bash
    fi
}

sdkman_install() {
    if [[ ! -f "$HOME/.sdkman/bin/sdkman-init.sh" ]]
    then
        curl -s "https://get.sdkman.io" | /opt/homebrew/bin/bash
    fi
}

sdkman_install_java_lts() {
    if [[ -s "$HOME/.sdkman/bin/sdkman-init.sh" ]]
    then
        # SDKMAN! requires sourcing inside a non-strict shell context
        # shellcheck disable=SC1091
        source "$HOME/.sdkman/bin/sdkman-init.sh"
        if [[ -n "${JAVA_SDKMAN_VERSION:-}" ]]
        then
            sdk install java "$JAVA_SDKMAN_VERSION"
        else
            sdk install java
        fi
    fi
}

zulu8_install() {
    brew install --cask zulu@8
}

intellij_install() {
    if [[ ! -d "/Applications/IntelliJ IDEA.app" ]]
    then
        brew install --cask intellij-idea
    else
        echo "IntelliJ IDEA already installed."
    fi
}

dotnet_install_sequence() {
    "$ROOT/scripts/setup-dotnet.sh"
}

if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    main "$@"
fi
