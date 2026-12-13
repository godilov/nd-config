#!/usr/bin/env bash

FILE=$(fd -t f '^[a-zA-Z0-9]*\.gpg$' ~/.password-store | sed -E "s/^.*password-store\/([a-zA-Z0-9/]+)\.gpg/\1/g" | fuzzel --dmenu)

if [[ -n $FILE ]]; then
    pass show -c "$FILE" && notify-send "Password" "$FILE is copied"
fi
