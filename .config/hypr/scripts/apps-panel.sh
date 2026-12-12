#!/usr/bin/env bash

BASE="$HOME/.config/hypr"
THEME=$(cat "$BASE/themes/current" 2>/dev/null || echo "dark")

exec rofi -show drun \
    -show-icons \
    -theme "$BASE/themes/$THEME/rofi.rasi"
