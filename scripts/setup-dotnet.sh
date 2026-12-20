#!/usr/bin/env bash

main() {

    cat << "EOF"
    _   _ _____ _____   ____  _____ _____ _   _ ____  
   | \ | | ____|_   _| / ___|| ____|_   _| | | |  _ \ 
   |  \| |  _|   | |   \___ \|  _|   | | | | | | |_) |
  _| |\  | |___  | |    ___) | |___  | | | |_| |  __/ 
 (_)_| \_|_____| |_|   |____/|_____| |_|  \___/|_|    
                                                                                                      
EOF
    if ! command -v dotnet &> /dev/null
    then 
        echo "Setting up .NET environment..."
        dotnet_install
        echo ".NET installed!"
        dotnet --version
    elif ! command -v rider &> /dev/null
        then
            rider_install
    else
        echo "Installed .NET SDKs:"
        dotnet --list-sdks
        echo "Installed .NET Runtimes:"
        dotnet --list-runtimes
        echo "Rider already installed."
        rider -v
    fi

    if command -v dotnet &> /dev/null && ! command -v dotnet-ef &> /dev/null
    then
        dotnet_ef_install
    fi
        
}

dotnet_install() {
    brew install dotnet

}

rider_install() {
    brew install --cask rider
}

dotnet_ef_install() {
    dotnet tool install --global dotnet-ef
}

if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    main "$@"
fi
