#!/bin/bash

ACTIONS=(
    "Lock"
    "Suspend"
    "Reboot"
    "Shutdown"
)

ACTION=$(printf '%s\n' "${ACTIONS[@]}" | fuzzel --dmenu)

case $ACTION in
"Lock")
    swaylock -f
    ;;
"Suspend")
    systemctl suspend
    ;;
"Reboot")
    systemctl reboot
    ;;
"Shutdown")
    systemctl poweroff
    ;;
*)
    exit 0
    ;;
esac
