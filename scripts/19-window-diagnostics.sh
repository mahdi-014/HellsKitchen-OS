#!/usr/bin/env bash
# HellsKitchen OS — Phase 19A.2 Read-Only Display & Window Management Diagnostics
# Strictly read-only. Zero sudo. Zero settings changes. Zero personal data collected.
# Saves a timestamped report under /home/mahdi/Ubuntu-Setup/logs/.
set -uo pipefail

REPO_ROOT="/home/mahdi/Ubuntu-Setup"
LOG_DIR="${REPO_ROOT}/logs"
STAMP="$(date +%Y%m%d-%H%M%S)"
REPORT="${LOG_DIR}/phase19a2-diagnostics-${STAMP}.txt"
BASELINE_MON="${REPO_ROOT}/backups/user-session-20261226-220719/monitors.xml"

mkdir -p "${LOG_DIR}"

run_report() {
  echo "============================================================"
  echo "HellsKitchen OS — Phase 19A.2 Live Diagnostics (${STAMP})"
  echo "============================================================"
  echo "SESSION_TYPE   : ${XDG_SESSION_TYPE:-unset}"
  echo "CURRENT_DESKTOP: ${XDG_CURRENT_DESKTOP:-unset}"
  echo "DBUS_SESSION   : $([[ -n "${DBUS_SESSION_BUS_ADDRESS:-}" ]] && echo 'present' || echo 'UNSET (run inside GNOME session for live values!)')"
  echo "GNOME_SHELL    : $(gnome-shell --version 2>/dev/null || dpkg-query -W -f='${Version}' gnome-shell 2>/dev/null || echo 'unknown')"
  echo ""

  echo "=== 1. DISPLAY & MONITOR CONFIGURATION (READ-ONLY) ==="
  echo "--- Sysfs DRM Connectors & Preferred Modes ---"
  for d in /sys/class/drm/card*-*; do
    [[ -f "${d}/status" ]] || continue
    st="$(cat "${d}/status")"
    printf "  %-20s : %s\n" "$(basename "${d}")" "${st}"
    if [[ "${st}" == "connected" && -f "${d}/modes" ]]; then
      echo "    modes (top 3): $(head -n 3 "${d}/modes" | tr '\n' ' ')"
    fi
  done

  echo "--- Live Mutter DisplayConfig (Wayland, read-only PyGI D-Bus) ---"
  if [[ -n "${DBUS_SESSION_BUS_ADDRESS:-}" ]]; then
    python3 - <<'PY' || true
try:
    from gi.repository import Gio, GLib
    bus = Gio.bus_get_sync(Gio.BusType.SESSION, None)
    res = bus.call_sync(
        "org.gnome.Mutter.DisplayConfig",
        "/org/gnome/Mutter/DisplayConfig",
        "org.gnome.Mutter.DisplayConfig",
        "GetCurrentState",
        None,
        None,
        Gio.DBusCallFlags.NONE,
        5000,
        None,
    )
    serial, monitors, logical_monitors, props = res.unpack()
    print(f"  Serial={serial}, layout-mode={props.get('layout-mode', 'unknown')}, supports-changing-layout-mode={props.get('supports-changing-layout-mode', 'unknown')}")
    print("  Physical Monitors:")
    for spec, modes, mprops in monitors:
        conn, vendor, product, mserial = spec
        cur = next((m for m in modes if m[6].get("is-current")), None)
        pref = next((m for m in modes if m[6].get("is-preferred")), None)
        chosen = cur or pref
        if chosen:
            _, w, h, rate, pref_scale, supp_scales, _ = chosen
            scales_str = ", ".join(f"{s:.2f} ({round(s*100)}%)" for s in supp_scales)
            print(f"    {conn} ({vendor} {product}): active={w}x{h}@{rate:.3f}Hz pref_scale={pref_scale:.2f} scales=[{scales_str}]")
        else:
            print(f"    {conn} ({vendor} {product}): no current/preferred mode reported")
    print("  Active Logical Monitors:")
    for x, y, scale, transform, primary, lm_mons, _ in logical_monitors:
        conns = ", ".join(m[0] for m in lm_mons)
        print(f"    {conns}: pos=({x},{y}) scale={scale:.2f} ({round(scale*100)}%) primary={primary} transform={transform}")
except Exception as e:
    print(f"  [WARN] Could not query Mutter DisplayConfig: {type(e).__name__}: {e}")
PY
  else
    echo "  [SKIP] DBUS_SESSION_BUS_ADDRESS unset — cannot query live Mutter DisplayConfig."
  fi

  echo "--- Live ~/.config/monitors.xml Summary ---"
  MON_XML="${HOME}/.config/monitors.xml"
  if [[ -r "${MON_XML}" ]]; then
    python3 - "${MON_XML}" <<'PY'
import sys, xml.etree.ElementTree as ET
tree = ET.parse(sys.argv[1])
root = tree.getroot()
for i, cfg in enumerate(root.findall("configuration"), 1):
    lm = cfg.findtext("layoutmode", "default")
    print(f"  Configuration #{i} (layoutmode={lm}):")
    for m in cfg.findall("logicalmonitor"):
        x = m.findtext("x", "?")
        y = m.findtext("y", "?")
        sc = m.findtext("scale", "1")
        prim = m.findtext("primary", "no")
        mon = m.find("monitor")
        spec = mon.find("monitorspec") if mon is not None else None
        mode = mon.find("mode") if mon is not None else None
        conn = spec.findtext("connector", "?") if spec is not None else "?"
        vend = spec.findtext("vendor", "?") if spec is not None else "?"
        prod = spec.findtext("product", "?") if spec is not None else "?"
        w = mode.findtext("width", "?") if mode is not None else "?"
        h = mode.findtext("height", "?") if mode is not None else "?"
        r = mode.findtext("rate", "?") if mode is not None else "?"
        print(f"    {conn} ({vend} {prod}): {w}x{h}@{r} pos=({x},{y}) scale={sc} ({round(float(sc)*100)}%) primary={prim}")
PY
    if [[ -r "${BASELINE_MON}" ]]; then
      if cmp -s "${MON_XML}" "${BASELINE_MON}"; then
        echo "  Compare vs baseline backup: IDENTICAL to 2026-12-26 backup"
      else
        echo "  Compare vs baseline backup: MODIFIED since 2026-12-26 backup"
      fi
    fi
  else
    echo "  [INFO] ${MON_XML} absent or unreadable in this context."
  fi

  echo "--- Mutter Experimental Features & Text Scaling ---"
  if [[ -n "${DBUS_SESSION_BUS_ADDRESS:-}" ]]; then
    echo "  experimental-features : $(gsettings get org.gnome.mutter experimental-features 2>/dev/null || echo 'N/A')"
    echo "  text-scaling-factor   : $(gsettings get org.gnome.desktop.interface text-scaling-factor 2>/dev/null || echo 'N/A')"
    echo "  scaling-factor (int)  : $(gsettings get org.gnome.desktop.interface scaling-factor 2>/dev/null || echo 'N/A')"
  else
    echo "  [SKIP] Run inside live GNOME session to read live GSettings."
  fi

  echo ""
  echo "=== 2. WINDOW PLACEMENT, FOCUS & STACKING ==="
  if [[ -n "${DBUS_SESSION_BUS_ADDRESS:-}" ]]; then
    for pair in \
      "org.gnome.mutter center-new-windows" \
      "org.gnome.mutter edge-tiling" \
      "org.gnome.mutter dynamic-workspaces" \
      "org.gnome.mutter workspaces-only-on-primary" \
      "org.gnome.mutter attach-modal-dialogs" \
      "org.gnome.mutter focus-change-on-pointer-rest" \
      "org.gnome.desktop.wm.preferences focus-mode" \
      "org.gnome.desktop.wm.preferences focus-new-windows" \
      "org.gnome.desktop.wm.preferences raise-on-click" \
      "org.gnome.desktop.wm.preferences auto-raise" \
      "org.gnome.desktop.wm.preferences auto-raise-delay" \
      "org.gnome.desktop.wm.preferences button-layout" \
      "org.gnome.desktop.interface enable-animations" \
      "org.gnome.desktop.interface locate-pointer" \
      "org.gnome.shell.app-switcher current-workspace-only" \
      "org.gnome.shell.window-switcher current-workspace-only" \
      "org.gnome.shell.window-switcher app-icon-mode"; do
      sc="${pair%% *}"
      k="${pair#* }"
      printf "  %-58s = %s\n" "${sc}.${k}" "$(gsettings get "${sc}" "${k}" 2>/dev/null || echo 'UNSUPPORTED')"
    done
  else
    echo "  [SKIP] DBUS_SESSION_BUS_ADDRESS unset."
  fi

  echo ""
  echo "=== 3. UBUNTU DOCK (CLICK, PREVIEW & MULTI-MONITOR) ==="
  if [[ -n "${DBUS_SESSION_BUS_ADDRESS:-}" ]]; then
    for k in dock-position dock-fixed autohide intellihide intellihide-mode hide-delay \
             click-action middle-click-action shift-click-action scroll-action \
             show-windows-preview default-windows-preview-to-open preview-size-scale \
             multi-monitor isolate-monitors isolate-workspaces minimize-shift \
             shortcut shortcut-text; do
      printf "  dash-to-dock.%-34s = %s\n" "${k}" "$(gsettings get org.gnome.shell.extensions.dash-to-dock "${k}" 2>/dev/null || echo 'UNSUPPORTED')"
    done
  else
    echo "  [SKIP] DBUS_SESSION_BUS_ADDRESS unset."
  fi

  echo ""
  echo "=== 4. TILING ASSISTANT ==="
  if [[ -n "${DBUS_SESSION_BUS_ADDRESS:-}" ]]; then
    for k in enable-tiling-popup tiling-popup-all-workspace enable-tile-animations \
             enable-untile-animations enable-raise-tile-group default-move-mode \
             focus-hint focus-hint-color focus-hint-outline-size focus-hint-outline-border-radius \
             focus-hint-outline-style maximize-with-gap single-screen-gap window-gap \
             tilegroups-in-app-switcher adapt-edge-tiling-to-favorite-layout \
             overridden-settings tile-left-half tile-right-half tile-maximize restore-window; do
      printf "  tiling-assistant.%-36s = %s\n" "${k}" "$(gsettings get org.gnome.shell.extensions.tiling-assistant "${k}" 2>/dev/null || echo 'UNSUPPORTED')"
    done
  else
    echo "  [SKIP] DBUS_SESSION_BUS_ADDRESS unset."
  fi

  echo ""
  echo "=== 5. ENABLED EXTENSIONS & BLUR MY SHELL ==="
  if [[ -n "${DBUS_SESSION_BUS_ADDRESS:-}" ]] && command -v gnome-extensions >/dev/null 2>&1; then
    echo "  Enabled extensions:"
    gnome-extensions list --enabled 2>/dev/null | sed 's/^/    - /' || echo "    [WARN] gnome-extensions list failed"
    BMS_DIR=""
    for c in "${HOME}/.local/share/gnome-shell/extensions/blur-my-shell@aunetx" "/usr/share/gnome-shell/extensions/blur-my-shell@aunetx"; do
      [[ -d "${c}" ]] && BMS_DIR="${c}" && break
    done
    if [[ -n "${BMS_DIR}" ]]; then
      BMS_VER="$(python3 -c "import json; print(json.load(open('${BMS_DIR}/metadata.json')).get('version','?'))" 2>/dev/null || echo '?')"
      echo "  Blur my Shell version: ${BMS_VER}"
      GS_BMS=()
      [[ -f "${BMS_DIR}/schemas/gschemas.compiled" ]] && GS_BMS=(--schemadir "${BMS_DIR}/schemas")
      for bk in \
        "panel blur" "panel static-blur" "panel override-background-dynamically" "panel unblur-in-overview" \
        "dash-to-dock blur" "dash-to-dock static-blur" "dash-to-dock unblur-in-overview" \
        "applications blur" "overview blur" "appfolder blur" "window-list blur" "coverflow-alt-tab blur"; do
        sub="${bk%% *}"; key="${bk#* }"
        printf "    blur-my-shell.%-46s = %s\n" "${sub}.${key}" "$(gsettings "${GS_BMS[@]}" get "org.gnome.shell.extensions.blur-my-shell.${sub}" "${key}" 2>/dev/null || echo 'N/A')"
      done
    fi
  else
    echo "  [SKIP] DBUS_SESSION_BUS_ADDRESS unset or gnome-extensions unavailable."
  fi

  echo ""
  echo "=== 6. WINDOW & MULTITASKING KEYBINDINGS ==="
  if [[ -n "${DBUS_SESSION_BUS_ADDRESS:-}" ]]; then
    for pair in \
      "org.gnome.desktop.wm.keybindings switch-applications" \
      "org.gnome.desktop.wm.keybindings switch-windows" \
      "org.gnome.desktop.wm.keybindings switch-group" \
      "org.gnome.desktop.wm.keybindings close" \
      "org.gnome.desktop.wm.keybindings minimize" \
      "org.gnome.desktop.wm.keybindings toggle-maximized" \
      "org.gnome.desktop.wm.keybindings maximize" \
      "org.gnome.desktop.wm.keybindings unmaximize" \
      "org.gnome.desktop.wm.keybindings move-to-monitor-left" \
      "org.gnome.desktop.wm.keybindings move-to-monitor-right" \
      "org.gnome.mutter.keybindings toggle-tiled-left" \
      "org.gnome.mutter.keybindings toggle-tiled-right" \
      "org.gnome.desktop.wm.keybindings switch-input-source" \
      "org.gnome.shell.keybindings toggle-overview" \
      "org.gnome.shell.keybindings show-screenshot-ui"; do
      sc="${pair%% *}"; k="${pair#* }"
      printf "  %-58s = %s\n" "${sc}.${k}" "$(gsettings get "${sc}" "${k}" 2>/dev/null || echo 'N/A')"
    done
    CUSTOMS="$(gsettings get org.gnome.settings-daemon.plugins.media-keys custom-keybindings 2>/dev/null || echo '@as []')"
    echo "  Custom keybindings list: ${CUSTOMS}"
    python3 - "${CUSTOMS}" <<'PY' 2>/dev/null || true
import ast, subprocess, sys
raw = sys.argv[1].strip()
if not raw.startswith("@as"):
    for p in ast.literal_eval(raw):
        sc = f"org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:{p}"
        name = subprocess.check_output(["gsettings", "get", sc, "name"], text=True).strip()
        bind = subprocess.check_output(["gsettings", "get", sc, "binding"], text=True).strip()
        print(f"    {name}: {bind}")
PY
  else
    echo "  [SKIP] DBUS_SESSION_BUS_ADDRESS unset."
  fi

  echo ""
  echo "=== 7. PHASE 19A CSS & RECENT SHELL / COMPOSITOR / GTK ERRORS ==="
  for ver in 3 4; do
    f="${HOME}/.config/gtk-${ver}.0/hellskitchen-window-controls.css"
    if [[ -f "${f}" ]]; then
      echo "  GTK${ver} managed CSS: PRESENT (${f})"
    else
      echo "  GTK${ver} managed CSS: absent"
    fi
  done
  if command -v journalctl >/dev/null 2>&1; then
    echo "--- Recent user journal errors (current boot, filtered, max 30 lines) ---"
    journalctl --user -b --no-pager -p warning..emerg 2>/dev/null | \
      grep -iE "gnome-shell|mutter|blur-my-shell|dash-to-dock|tiling-assistant|gtk|css|wayland|clutter|js error|stack trace|fractional|scale" | \
      tail -n 30 || echo "  (none matched or journal inaccessible)"
  else
    echo "  [SKIP] journalctl unavailable."
  fi

  echo ""
  echo "=== 8. PHASE 19A.2 DIAGNOSTIC SUMMARY ==="
  echo "Report saved to: ${REPORT}"
  echo "NO settings were changed. Paste this output/report back before running --apply."
}

run_report | tee "${REPORT}"
