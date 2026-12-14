#!/usr/bin/env bash

nd-select() {
    printf '%s\n' "$@" | fuzzel --dmenu
}

nd-action() {
    case $(nd-select "System" "Secrets" "Networks" "Bluetooth" "Audio") in
    System)
        nd-system
        ;;
    Secrets)
        nd-secrets
        ;;
    Networks)
        nd-networks
        ;;
    Bluetooth)
        nd-bluetooth
        ;;
    Audio)
        nd-audio
        ;;
    *)
        exit 0
        ;;
    esac
}

nd-system() {
    case $(nd-select "Lock" "Suspend" "Reboot" "Shutdown" "Quit") in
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
}

nd-secrets() {
    local secret
    local -a secrets

    secrets=$(fd -t f '^[a-zA-Z0-9]*\.gpg$' ~/.password-store | sed -E "s/^.*password-store\/([a-zA-Z0-9/]+)\.gpg/\1/g")
    secret=$(nd-select "${secrets[@]}")

    if [[ -n $secret ]]; then
        pass show -c "$secret" && notify-send "Secrets" "$secret is copied"
    fi
}

nd-networks() {
    local network
    local -a networks

    networks=$(nmcli -g SSID device wifi list --rescan auto | sed '/^$/d' | sort -u)
    network=$(nd-select "${networks[@]}")

    if [[ -n $network ]]; then
        nmcli device wifi connect "$network" && notify-send "Networks" "$network is connected"
    fi
}

nd-bluetooth() {
    local device
    local -a devices

    devices=$(bluetoothctl devices Paired | sed 's/^Device //')
    device=$(nd-select "${devices[@]}")

    if [[ -n $device ]]; then
        if bluetoothctl info "${device%% *}" | grep -q "Connected: yes"; then
            bluetoothctl disconnect "${device%% *}" &&
                notify-send -a "NdShellBluetooth" "Bluetooth" "Disconnected: ${device#* }"
        else
            bluetoothctl connect "${device%% *}" &&
                notify-send -a "NdShellBluetooth" "Bluetooth" "Connected: ${device#* }"
        fi
    fi
}

nd-audio() {
    local device
    local -a devices

    devices=$(wpctl status | awk '
        /Sinks:/   { type = "Sink"; next }
        /Sources:/ { type = "Source"; next }
        /Devices:|Sink endpoints:|Source endpoints:|Filters:|Streams:/ {
            type = ""
            next
        }

        type && match($0, /[0-9]+\./) {
            id = substr($0, RSTART, RLENGTH - 1)
            name = substr($0, RSTART + RLENGTH)

            sub(/^[[:space:]]+/, "", name)
            sub(/[[:space:]]+\[vol:.*\]/, "", name)

            print id, name, "(" type ")"
        }
    ')

    device=$(nd-select "${devices[@]}")

    if [[ -n $device ]]; then
        wpctl set-default "${device%% *}" && notify-send -a "NdShellAudio" "Audio" "Select: $device"
    fi
}

nd-controls() {
    local action=$1
    local argument=$2

    case $action in
    audio-sink)
        local volume

        wpctl set-volume @DEFAULT_AUDIO_SINK@ "$argument" -l 1.0 || return

        volume=$(wpctl get-volume @DEFAULT_AUDIO_SINK@)
        volume=$(awk '{printf "%.0f", $2 * 100}' <<<"$volume")

        notify-send -a "NdShellAudioSink" -h int:value:"$volume" "Audio" "Sink Volume: $volume%"
        ;;

    audio-source)
        local volume

        wpctl set-volume @DEFAULT_AUDIO_SOURCE@ "$argument" -l 1.0 || return

        volume=$(wpctl get-volume @DEFAULT_AUDIO_SOURCE@)
        volume=$(awk '{printf "%.0f", $2 * 100}' <<<"$volume")

        notify-send -a "NdShellAudioSource" -h int:value:"$volume" "Audio" "Source Volume: $volume%"
        ;;

    audio-sink-toggle)
        local volume

        wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle || return

        wpctl get-volume @DEFAULT_AUDIO_SINK@ | grep -q MUTED &&
            volume="Muted" || volume="Unmuted"

        notify-send -a "NdShellAudioSink" "Audio" "Sink $volume"
        ;;

    audio-source-toggle)
        local volume

        wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle || return

        wpctl get-volume @DEFAULT_AUDIO_SOURCE@ | grep -q MUTED &&
            volume="Muted" || volume="Unmuted"

        notify-send -a "NdShellAudioSource" "Audio" "Source $volume"
        ;;

    light-screen)
        local val
        local max
        local light

        brightnessctl --class=backlight set "$argument" || return

        val=$(brightnessctl --class=backlight get)
        max=$(brightnessctl --class=backlight max)
        light=$((val * 100 / max))

        notify-send -a "NdShellLightScreen" -h int:value:"$light" "Light" "Screen: $light%"
        ;;

    light-keyboard)
        local val
        local max
        local light

        brightnessctl --device='*::kbd_backlight' set "$argument" || return

        val=$(brightnessctl --device='*::kbd_backlight' get)
        max=$(brightnessctl --device='*::kbd_backlight' max)
        light=$((val * 100 / max))

        notify-send -a "NdShellLightKeyboard" -h int:value:"$light" "Light" "Keyboard: $light%"
        ;;
    esac
}
