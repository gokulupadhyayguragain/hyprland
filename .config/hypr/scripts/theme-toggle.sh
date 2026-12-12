#!/usr/bin/env bash

set -euo pipefail

BASE="$HOME/.config/hypr"
THEMES="$BASE/themes"
STATE="$THEMES/current"

# Read current theme
CURRENT=$(cat "$STATE" 2>/dev/null || echo "dark")

# Select next theme or accept explicit argument
if [[ "${1:-toggle}" == "dark" || "${1:-toggle}" == "light" ]]; then
    NEXT="$1"
elif [[ "$CURRENT" == "dark" ]]; then
    NEXT="light"
else
    NEXT="dark"
fi

# Validate
if [[ ! -d "$THEMES/$NEXT" ]]; then
    echo "Theme directory not found: $THEMES/$NEXT"
    exit 1
fi

# Save selected theme atomically
printf '%s\n' "$NEXT" > "$STATE.tmp"
mv "$STATE.tmp" "$STATE"

# 1. GTK appearance
if [[ "$NEXT" == "dark" ]]; then
    gsettings set org.gnome.desktop.interface gtk-theme 'Adwaita-dark'
    gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'

    ACTIVE_BORDER="rgba(f0d99aff)"
    INACTIVE_BORDER="rgba(526078aa)"
else
    gsettings set org.gnome.desktop.interface gtk-theme 'Adwaita'
    gsettings set org.gnome.desktop.interface color-scheme 'prefer-light'

    ACTIVE_BORDER="rgba(315f9bff)"
    INACTIVE_BORDER="rgba(cbd5e1ff)"
fi

# 2. Hyprland borders
if command -v hyprctl >/dev/null 2>&1; then
    hyprctl keyword general:col.active_border "$ACTIVE_BORDER" >/dev/null
    hyprctl keyword general:col.inactive_border "$INACTIVE_BORDER" >/dev/null
fi

# 3. Waybar theme
cp "$THEMES/$NEXT/waybar.css" \
   "$BASE/applications/waybar/style.css"

# 4. Kitty theme for future terminals
cp "$THEMES/$NEXT/kitty.conf" \
   "$BASE/applications/kitty/theme.conf"

# 5. Restart Waybar with selected CSS
if pgrep -x waybar >/dev/null 2>&1; then
    pkill -x waybar
    waybar \
        -c "$BASE/applications/waybar/config.jsonc" \
        -s "$BASE/applications/waybar/style.css" \
        >/dev/null 2>&1 &
fi

echo "Theme changed to: $NEXT"
