#!/bin/bash

set -e 

# Check if the script is run with root privileges
if [[ $EUID -ne 0 ]]; then
   echo -e "${RED}[ERROR] This script must be run as root or with sudo.${RESET}"
   exit 1
fi

install_deps() {
    if command -v dnf >/dev/null 2>&1; then
        dnf --setopt=install_weak_deps=False install python3-opencv
    elif command -v apt >/dev/null 2>&1; then
        apt install python3-opencv
    else
        echo "Unknown Distro"
        exit 1
    fi
}

uninstall_deps() {
    if command -v dnf >/dev/null 2>&1; then
        dnf remove python3-opencv
    elif command -v apt >/dev/null 2>&1; then
        apt remove python3-opencv
    else
        echo "Unknown Distro"
        exit 1
    fi
}

install_app() {
    echo "Installing source/service files..."
    cp src/autobright /usr/bin/autobright
    cp services/autobright.service /etc/systemd/system/autobright.service

    echo "Enabling background daemon..."
    systemctl daemon-reload
    systemctl enable --now autobright.service
}

uninstall_app() {
    echo "Stopping background daemon..."
    systemctl disable autobright.service

    echo "Deleting source files..."
    rm /usr/bin/autobright
    rm /etc/systemd/system/autobright.service

    echo "Deleting config file..."
    rm -rf /etc/autobright

    echo "Reloading systemd..."
    systemctl daemon-reload
}

main() {
    if [[ $# -eq 1 ]]; then
        if [[ "$1" == "install" ]]; then
            install_deps
            install_app
        elif [[ "$1" == "uninstall" ]]; then
            uninstall_deps
            uninstall_app
        else
            echo "Invalid usage, $0 [install|uninstall]"
            exit 1
        fi
    else
        echo "Invalid usage, $0 [install|uninstall]"
        exit 1
    fi
}

main "$@"