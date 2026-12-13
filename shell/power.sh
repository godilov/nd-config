#!/usr/bin/env bash

source "$(dirname "${BASH_SOURCE[0]}")/selects.sh"

case $(selects "Lock" "Suspend" "Reboot" "Shutdown" "Quit") in
Lock)
    swaylock -f
    ;;
Suspend)
    systemctl suspend
    ;;
Reboot)
    systemctl reboot
    ;;
Shutdown)
    systemctl poweroff
    ;;
Quit)
    niri msg action quit
    ;;
*)
    exit 0
    ;;
esac
