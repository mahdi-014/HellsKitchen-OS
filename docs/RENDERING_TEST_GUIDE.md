# Controlled Rendering & Animation A/B Test Guide — Phase 19A.3

**Observed Host Journal Errors (`phase19a2-diagnostics-20261227-024229.txt`):**
1. `Can't update stage views actor unnamed [ClutterActor] is on because it needs an allocation.` *(repeated bursts — Clutter/Mutter warning when an actor updates before allocation)*
2. `Error in size change accounting.` *(repeated — classic GNOME Shell / Tiling Assistant animation hook mismatch)*
3. `value "inf" of type 'gdouble' is invalid or out of range for property 'scale-x'` / `'scale-y'` *(division-by-zero actor scale math during animation/preview/resize — occurred 2s after `size change accounting` at `02:34:34`)*

> [!NOTE]
> Never restart GNOME Shell with `Alt+F2` → `r` on **Wayland**. Never permanently disable extensions while diagnosing. Every test below records a fresh start timestamp (`--since`) and **automatically restores** your exact original settings on `--finish`.

---

## 1. Controlled Test Matrix

| Test | What Changes Temporarily | What It Isolates |
| :--- | :--- | :--- |
| **`test0`** | **Nothing** (baseline) | Current error rate & flicker baseline |
| **`test1`** | Disables **`blur-my-shell@aunetx`** ONLY | Whether static blur/dynamic panel toggle causes flicker or `stage views` warnings |
| **`test2`** | Disables Tiling Assistant **`enable-tile-animations` & `enable-untile-animations`** ONLY | Whether Tiling Assistant causes `Error in size change accounting` or `scale-x/y = inf` |
| **`test3`** | Disables **`org.gnome.desktop.interface.enable-animations`** ONLY | Whether GNOME Shell's own animations trigger the flicker/errors |
| **`test4`** | Disables Ubuntu Dock **`show-windows-preview`** ONLY | Whether Dock thumbnail preview sizing triggers `scale-x/y = inf` |

---

## 2. Repeatable Manual Test Sequence (~45–60s per test)

Perform the **same** actions for every test:
1. Open **Files**.
2. Open **Terminal** (Ptyxis).
3. Minimize and restore both from the **Dock**.
4. Open a second **Files** window.
5. Switch between **Files** previews from the **Dock**.
6. Maximize and restore a window.
7. Tile left (`Super+Left`) and tile right (`Super+Right`).
8. Move a window between monitors (`Super+Shift+Left`/`Right`).
9. Open and close **GNOME Overview** (`Super`).

Note visually whether opening/closing flicker occurred, **and** wait for `--finish` to print fresh journal error counts since that test began!

---

## 3. Exact Host Commands (Run One Test at a Time)

```bash
# Test 0 — Baseline
/home/mahdi/Ubuntu-Setup/scripts/19-animation-test.sh --start test0
# ...perform the 9 steps above...
/home/mahdi/Ubuntu-Setup/scripts/19-animation-test.sh --finish

# Test 1 — Isolate Blur my Shell
/home/mahdi/Ubuntu-Setup/scripts/19-animation-test.sh --start test1
# ...perform the 9 steps above...
/home/mahdi/Ubuntu-Setup/scripts/19-animation-test.sh --finish

# Test 2 — Isolate Tiling Assistant tile/untile animations
/home/mahdi/Ubuntu-Setup/scripts/19-animation-test.sh --start test2
# ...perform the 9 steps above...
/home/mahdi/Ubuntu-Setup/scripts/19-animation-test.sh --finish

# Test 3 — Isolate GNOME global animations
/home/mahdi/Ubuntu-Setup/scripts/19-animation-test.sh --start test3
# ...perform the 9 steps above...
/home/mahdi/Ubuntu-Setup/scripts/19-animation-test.sh --finish

# Test 4 — Isolate Ubuntu Dock preview thumbnails
/home/mahdi/Ubuntu-Setup/scripts/19-animation-test.sh --start test4
# ...perform the 9 steps above...
/home/mahdi/Ubuntu-Setup/scripts/19-animation-test.sh --finish
```

### Quick Standalone Log Snapshot Anytime (Read-Only)
```bash
/home/mahdi/Ubuntu-Setup/scripts/19-rendering-diagnostics.sh
# or scoped to a timestamp:
/home/mahdi/Ubuntu-Setup/scripts/19-rendering-diagnostics.sh --since "2026-12-27 03:00:00"
```

### Emergency Restore (If Interrupted)
```bash
/home/mahdi/Ubuntu-Setup/scripts/19-animation-test.sh --restore
```

---

## 4. Interpreting Results
Compare the 5 saved reports under `~/Ubuntu-Setup/logs/phase19a3-ab-test*.txt`:
- If **`Error in size change accounting`** or **`scale-x/y = inf`** drops to **0** in `test2` → keep Tiling Assistant active for snapping, and consider turning off only `enable-tile-animations`/`enable-untile-animations`.
- If flicker or **`stage views`** drops sharply in `test1` → inspect Blur my Shell `panel.override-background-dynamically` or `dash-to-dock.unblur-in-overview` before deciding whether to adjust Blur my Shell.
- If errors persist equally in `test0–test4` → upstream GNOME Shell `50.1` / Mutter `50` warning; keep watching official Ubuntu updates (`unattended-upgrades`).
- Share the 5 summary counts back so any permanent change is strictly evidence-based!
