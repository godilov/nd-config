#!/usr/bin/env bash

selects() {
    printf '%s\n' "$@" | fuzzel --dmenu
}
