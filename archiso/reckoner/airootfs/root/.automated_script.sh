#!/usr/bin/env bash
# Reckoner OS live ISO: start the installer on tty1. Ctrl+C drops to a shell.
if [[ $(tty) == "/dev/tty1" ]]; then
    # Wait for pacman-init/network setup before the installer needs them.
    systemctl is-system-running --wait 2>/dev/null || true
    clear
    cat /etc/motd
    echo
    echo "Starting the Reckoner OS installer. Ctrl+C returns to a root shell."
    /usr/local/bin/reckoner-install
fi
