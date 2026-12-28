#!/usr/bin/env bash
# HellsKitchen OS Recovery Module — Desktop (Approved Final State through Phase 19E)
# Zero hardcoded paths. NO traffic-light CSS. NO display scaling override.
# Sets native right-side :minimize,maximize,close, Graphite Blue prefs, Dock minimize-or-previews,
# smart placement, current-workspace tiling popup, and subtle #64A8FF focus outline.
set -euo pipefail

DO_APPLY=0
[[ "${1:-}" == "--apply" ]] && DO_APPLY=1

echo "[desktop] Mode: $([[ "${DO_APPLY}" -eq 1 ]] && echo 'APPLY' || echo 'DRY-RUN')"
if [[ "${DO_APPLY}" -eq 1 && -z "${DBUS_SESSION_BUS_ADDRESS:-}" ]]; then
  echo "ERROR: DBUS_SESSION_BUS_ADDRESS unset — run inside active GNOME Wayland session." >&2
  exit 1
fi

apply_gs() {
  local sc="$1" k="$2" val="$3" label="$4"
  if ! gsettings list-keys "${sc}" 2>/dev/null | grep -qx "${k}"; then
    echo "  [SKIP] ${label}: ${sc}.${k} unsupported on this GNOME version"
    return 0
  fi
  local cur
  cur="$(gsettings get "${sc}" "${k}" 2>/dev/null || echo '')"
  if [[ "${cur}" == "${val}" ]]; then
    echo "  [OK] ${label}: ${cur}"
  elif [[ "${DO_APPLY}" -eq 0 ]]; then
    echo "  [DRY-RUN] ${label}: ${sc}.${k}: ${cur} -> ${val}"
  else
    gsettings set "${sc}" "${k}" "${val}"
    echo "  [APPLIED] ${label}: ${sc}.${k}: ${cur} -> ${val}"
  fi
}

# Appearance & Typography (Graphite Focus + Blue Glass)
apply_gs "org.gnome.desktop.interface" "color-scheme" "'prefer-dark'" "Dark mode"
apply_gs "org.gnome.desktop.interface" "accent-color" "'blue'" "Native blue accent"
apply_gs "org.gnome.desktop.interface" "font-name" "'Inter 11'" "Interface font"
apply_gs "org.gnome.desktop.interface" "document-font-name" "'Inter 11'" "Document font"
apply_gs "org.gnome.desktop.interface" "monospace-font-name" "'JetBrains Mono 11'" "Monospace font"
apply_gs "org.gnome.desktop.interface" "icon-theme" "'Papirus-Dark'" "Icon theme"
apply_gs "org.gnome.desktop.interface" "cursor-theme" "'Bibata-Modern-Ice'" "Cursor theme"
apply_gs "org.gnome.desktop.interface" "cursor-size" "24" "Cursor size"
apply_gs "org.gnome.desktop.interface" "show-battery-percentage" "true" "Battery percentage"
apply_gs "org.gnome.desktop.interface" "clock-show-weekday" "true" "Clock weekday"
apply_gs "org.gnome.desktop.interface" "clock-show-date" "true" "Clock date"
apply_gs "org.gnome.desktop.interface" "enable-animations" "true" "Smooth animations"

# Window Controls & Smart Multitasking (NATIVE right-side — ZERO traffic-light CSS!)
apply_gs "org.gnome.desktop.wm.preferences" "button-layout" "':minimize,maximize,close'" "Native right-side buttons"
apply_gs "org.gnome.desktop.wm.preferences" "titlebar-uses-system-font" "false" "Custom titlebar font"
apply_gs "org.gnome.desktop.wm.preferences" "titlebar-font" "'Inter Semi Bold 11'" "Titlebar font"
apply_gs "org.gnome.desktop.wm.preferences" "focus-mode" "'click'" "Click-to-focus"
apply_gs "org.gnome.desktop.wm.preferences" "raise-on-click" "true" "Raise on click"
apply_gs "org.gnome.desktop.wm.preferences" "auto-raise" "false" "Disable auto-raise"
apply_gs "org.gnome.mutter" "center-new-windows" "false" "Smart non-overlapping placement"
apply_gs "org.gnome.mutter" "dynamic-workspaces" "true" "Dynamic workspaces"

# Ubuntu Dock (floating pill, minimize-or-previews, middle-click launch)
apply_gs "org.gnome.shell.extensions.dash-to-dock" "dock-position" "'BOTTOM'" "Dock position"
apply_gs "org.gnome.shell.extensions.dash-to-dock" "extend-height" "false" "Floating dock"
apply_gs "org.gnome.shell.extensions.dash-to-dock" "always-center-icons" "true" "Center dock icons"
apply_gs "org.gnome.shell.extensions.dash-to-dock" "dock-fixed" "false" "Auto-hide dock"
apply_gs "org.gnome.shell.extensions.dash-to-dock" "autohide" "true" "Dock autohide"
apply_gs "org.gnome.shell.extensions.dash-to-dock" "intellihide" "true" "Dock intellihide"
apply_gs "org.gnome.shell.extensions.dash-to-dock" "dash-max-icon-size" "42" "Dock icon size"
apply_gs "org.gnome.shell.extensions.dash-to-dock" "transparency-mode" "'FIXED'" "Dock transparency mode"
apply_gs "org.gnome.shell.extensions.dash-to-dock" "background-opacity" "0.64" "Dock opacity"
apply_gs "org.gnome.shell.extensions.dash-to-dock" "custom-background-color" "true" "Custom dock color"
apply_gs "org.gnome.shell.extensions.dash-to-dock" "background-color" "'#1c2434'" "Dock blue-grey tint"
apply_gs "org.gnome.shell.extensions.dash-to-dock" "running-indicator-style" "'DOTS'" "Running dot indicators"
apply_gs "org.gnome.shell.extensions.dash-to-dock" "custom-theme-customize-running-dots" "true" "Custom dot color flag"
apply_gs "org.gnome.shell.extensions.dash-to-dock" "custom-theme-running-dots-color" "'#64a8ff'" "Soft blue running dots"
apply_gs "org.gnome.shell.extensions.dash-to-dock" "click-action" "'minimize-or-previews'" "Dock click minimize-or-previews"
apply_gs "org.gnome.shell.extensions.dash-to-dock" "middle-click-action" "'launch'" "Middle-click new window"
apply_gs "org.gnome.shell.extensions.dash-to-dock" "show-mounts" "false" "Hide dock mounts"
apply_gs "org.gnome.shell.extensions.dash-to-dock" "show-trash" "false" "Hide dock trash"
apply_gs "org.gnome.shell.extensions.dash-to-dock" "multi-monitor" "false" "Dock on primary monitor"

# Tiling Assistant (current-workspace popup + thin 2px #64A8FF focus outline)
apply_gs "org.gnome.shell.extensions.tiling-assistant" "tiling-popup-all-workspace" "false" "Tiling popup current workspace"
apply_gs "org.gnome.shell.extensions.tiling-assistant" "focus-hint" "3" "Static active window outline"
apply_gs "org.gnome.shell.extensions.tiling-assistant" "focus-hint-outline-style" "1" "Border-only outline"
apply_gs "org.gnome.shell.extensions.tiling-assistant" "focus-hint-outline-size" "2" "Thin 2px outline"
apply_gs "org.gnome.shell.extensions.tiling-assistant" "focus-hint-outline-border-radius" "12" "Rounded outline corners"
apply_gs "org.gnome.shell.extensions.tiling-assistant" "focus-hint-color" "'rgb(100,168,255)'" "Soft blue #64A8FF outline"

# Nautilus safe defaults (does NOT force global list-view)
apply_gs "org.gnome.nautilus.preferences" "default-sort-order" "'name'" "Nautilus alphabetical sort"
apply_gs "org.gnome.nautilus.preferences" "click-policy" "'double'" "Nautilus double-click"
apply_gs "org.gnome.nautilus.preferences" "show-hidden-files" "false" "Nautilus hidden off by default"
apply_gs "org.gnome.nautilus.preferences" "show-delete-permanently" "false" "Nautilus Trash confirmation"
apply_gs "org.gtk.gtk4.Settings.FileChooser" "sort-directories-first" "true" "GTK4 folders before files"

echo "[desktop] Untouched by design: monitors.xml / scaling, favorite-apps order, custom traffic-light CSS (not applied)."
