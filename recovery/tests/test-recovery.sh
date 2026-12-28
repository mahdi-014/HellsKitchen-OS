#!/usr/bin/env bash
# HellsKitchen OS — Phase 20A Isolated Recovery Verification & Test Suite
# Validates all 10 required safety/integrity checks inside an isolated temporary HOME.
# NEVER touches live GNOME settings, real $HOME, or existing backups.
set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REC_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
REPO_ROOT="$(cd "${REC_DIR}/.." && pwd)"

PASS=0; FAIL=0
ok()  { echo "[PASS] $*"; PASS=$((PASS + 1)); }
bad() { echo "[FAIL] $*"; FAIL=$((FAIL + 1)); }

echo "=== HellsKitchen OS Phase 20A Recovery Verification ==="

# 1. Syntax check all recovery & Phase 20 scripts
for sh in \
  "${REC_DIR}/setup.sh" \
  "${REC_DIR}"/modules/*.sh \
  "${REPO_ROOT}/scripts/20-backup.sh" \
  "${REPO_ROOT}/scripts/20-backup-verify.sh" \
  "${REPO_ROOT}/scripts/20-recovery-audit.sh"; do
  if [[ -f "${sh}" ]] && bash -n "${sh}" 2>/dev/null; then
    ok "Syntax OK: ${sh#${REPO_ROOT}/}"
  else
    bad "Syntax/missing error: ${sh#${REPO_ROOT}/}"
  fi
done

# 2. Validate JSON manifests & duplicate module check
python3 - "${REC_DIR}" <<'PY' && ok "Manifests valid JSON, zero duplicate modules" || bad "Manifest validation failed"
import json, os, sys
rd = sys.argv[1]
apps = json.load(open(os.path.join(rd, "manifests/applications.json")))
mods = json.load(open(os.path.join(rd, "manifests/modules.json")))
assert "categories" in apps and "essential" in apps["categories"]
names = [m["name"] for m in mods["approved_modules"]]
assert len(names) == len(set(names)), f"Duplicate modules: {names}"
for m in mods["approved_modules"]:
    p = os.path.join(rd, m["script"])
    assert os.path.isfile(p) and os.access(p, os.X_OK), f"Missing/non-exec module: {p}"
PY

# 3. Ensure ZERO hardcoded /home/mahdi in recovery/ entry point or modules
if grep -rn "/home/mahdi" "${REC_DIR}/setup.sh" "${REC_DIR}/modules/" >/dev/null 2>&1; then
  bad "Hardcoded /home/mahdi detected inside recovery/!"
else
  ok "Zero hardcoded /home/mahdi assumptions in recovery/"
fi

# 4. Ensure NO superseded configs inside approved modules
if grep -rnE "close,minimize,maximize:|hellskitchen-window-controls\.css|focus-or-appspread|local/opt/antigravity-ide" "${REC_DIR}/modules/desktop.sh" "${REC_DIR}/modules/input.sh" >/dev/null 2>&1; then
  bad "Superseded setting detected inside approved recovery modules!"
else
  ok "Zero superseded configs in approved desktop/input modules"
fi

# 5. Isolated fake-HOME backup -> verify -> tamper/credential/traversal rejection -> simulated restore
python3 - "${REPO_ROOT}" <<'PY' && ok "Isolated backup, verify, tamper/credential/traversal & simulated restore tests PASSED" || bad "Isolated recovery simulation failed"
import hashlib, io, json, os, subprocess, sys, tarfile, tempfile

repo = sys.argv[1]
b_sh = os.path.join(repo, "scripts/20-backup.sh")
v_sh = os.path.join(repo, "scripts/20-backup-verify.sh")
r_sh = os.path.join(repo, "recovery/modules/restore-config.sh")

with tempfile.TemporaryDirectory(prefix="hk20-test-") as td:
    fake_home = os.path.join(td, "src_home")
    dst_home  = os.path.join(td, "dst_home")
    out_root  = os.path.join(td, "backups")
    os.makedirs(os.path.join(fake_home, ".config/gtk-3.0"), exist_ok=True)
    os.makedirs(os.path.join(fake_home, ".ssh"), exist_ok=True)
    os.makedirs(dst_home); os.makedirs(out_root)

    # Plant legitimate allowlisted configs + extensionless PNG wallpaper + decoy secrets!
    open(os.path.join(fake_home, ".config/gtk-3.0/bookmarks"), "w").write(f"file://{fake_home}/Development Development\n")
    open(os.path.join(fake_home, ".config/starship.toml"), "w").write("[character]\nsuccess_symbol = '❯'\n")
    open(os.path.join(fake_home, ".config/monitors.xml"), "w").write("<monitors version='2'/>\n")
    # Valid minimal PNG header + padding (extensionless ~/.config/background!)
    open(os.path.join(fake_home, ".config/background"), "wb").write(b"\x89PNG\r\n\x1a\n" + b"\x00" * 128)
    open(os.path.join(fake_home, ".ssh/id_ed25519"), "w").write("DECOY-SECRET-KEY")
    open(os.path.join(fake_home, ".env"), "w").write("API_KEY=DECOY")

    env = os.environ.copy()
    env["HOME"] = fake_home
    env["HELLSKITCHEN_BACKUP_ROOT"] = out_root
    env.pop("DBUS_SESSION_BUS_ADDRESS", None)

    # Create isolated test backup archive
    rb = subprocess.run([b_sh, "--apply"], env=env, text=True, capture_output=True)
    assert rb.returncode == 0, rb.stdout + rb.stderr
    tars = [os.path.join(out_root, f) for f in os.listdir(out_root) if f.endswith(".tar.gz")]
    assert len(tars) == 1, f"Expected 1 tarball, got {tars}"
    tar_path = tars[0]
    stage_dir = tar_path[:-7]

    # Verify strict 0700 / 0600 permissions
    assert (os.stat(stage_dir).st_mode & 0o777) == 0o700, oct(os.stat(stage_dir).st_mode)
    assert (os.stat(tar_path).st_mode & 0o777) == 0o600, oct(os.stat(tar_path).st_mode)
    assert (os.stat(tar_path + ".sha256").st_mode & 0o777) == 0o600

    # Verify passes all completeness checks (allow offline dconf in headless sandbox) & WARN counter matches 5!
    rv = subprocess.run([v_sh, tar_path, "--allow-offline-dconf"], env=env, text=True, capture_output=True)
    assert rv.returncode == 0 and "FAIL=0" in rv.stdout, rv.stdout + rv.stderr
    assert "WARN=5" in rv.stdout, f"Expected exact WARN=5 for 5 offline dconf exports, got:\n{rv.stdout}"

    # Verify restored file SHA-256 content hashes match source archive (NOT filename-only!)
    ext_check_src = os.path.join(td, "src_check")
    os.makedirs(ext_check_src, exist_ok=True)
    with tarfile.open(tar_path, "r:gz") as tf:
        tf.extractall(ext_check_src)
    src_root = os.path.join(ext_check_src, os.path.basename(stage_dir))

    # Missing required component fixture MUST FAIL non-zero!
    incomplete = os.path.join(td, "incomplete.tar.gz")
    with tarfile.open(tar_path, "r:gz") as src_tf, tarfile.open(incomplete, "w:gz") as dst_tf:
        for m in src_tf.getmembers():
            if m.name.endswith("hellskitchen.zsh"):
                continue
            dst_tf.addfile(m, src_tf.extractfile(m) if m.isfile() else None)
    open(incomplete + ".sha256", "w").write(hashlib.sha256(open(incomplete, "rb").read()).hexdigest() + "  incomplete.tar.gz\n")
    rv_inc = subprocess.run([v_sh, incomplete, "--allow-offline-dconf"], env=env, text=True, capture_output=True)
    assert rv_inc.returncode != 0 and "hellskitchen.zsh" in rv_inc.stdout, rv_inc.stdout

    # Standalone execution test from extracted archive as a DIFFERENT user/HOME + isolated XDG + memory backend!
    ext_dir = os.path.join(td, "standalone_extract")
    os.makedirs(ext_dir)
    with tarfile.open(tar_path, "r:gz") as tf:
        tf.extractall(ext_dir)
    extracted_root = os.path.join(ext_dir, os.path.basename(stage_dir))
    sa_env = os.environ.copy()
    sa_env["HOME"] = dst_home
    sa_env["USER"] = "testuser"
    sa_env["XDG_CONFIG_HOME"] = os.path.join(dst_home, ".config")
    sa_env["XDG_DATA_HOME"] = os.path.join(dst_home, ".local/share")
    sa_env["XDG_CACHE_HOME"] = os.path.join(dst_home, ".cache")
    sa_env["GSETTINGS_BACKEND"] = "memory"
    sa_env["HELLSKITCHEN_BACKUP_ROOT"] = os.path.join(td, "nested_backups")
    os.makedirs(sa_env["HELLSKITCHEN_BACKUP_ROOT"], exist_ok=True)
    for var in ("DBUS_SESSION_BUS_ADDRESS", "WAYLAND_DISPLAY", "DISPLAY", "XDG_RUNTIME_DIR"):
        sa_env.pop(var, None)

    ra = subprocess.run([os.path.join(extracted_root, "recovery/setup.sh"), "--audit"], env=sa_env, text=True, capture_output=True, cwd=extracted_root)
    assert ra.returncode == 0, ra.stdout + ra.stderr
    rd = subprocess.run([os.path.join(extracted_root, "recovery/setup.sh"), "--dry-run"], env=sa_env, text=True, capture_output=True, cwd=extracted_root)
    assert rd.returncode == 0 and "Home: " + dst_home in rd.stdout, rd.stdout + rd.stderr

    # Reject checksum mismatch
    sha_file = tar_path + ".sha256"
    orig_sha = open(sha_file).read()
    open(sha_file, "w").write("0" * 64 + "  " + os.path.basename(tar_path) + "\n")
    rv_bad = subprocess.run([v_sh, tar_path, "--allow-offline-dconf"], env=env, text=True, capture_output=True)
    assert rv_bad.returncode != 0, "Expected checksum mismatch rejection!"
    open(sha_file, "w").write(orig_sha)

    # Reject unsafe traversal archive
    evil = os.path.join(td, "evil.tar.gz")
    with tarfile.open(evil, "w:gz") as tf:
        ti = tarfile.TarInfo("../escape"); ti.size = 1
        tf.addfile(ti, io.BytesIO(b"x"))
    rv_evil = subprocess.run([v_sh, evil], env=env, text=True, capture_output=True)
    assert rv_evil.returncode != 0, "Expected path-traversal rejection!"

    # Reject forbidden credential inside archive
    cred_tar = os.path.join(td, "cred.tar.gz")
    with tarfile.open(cred_tar, "w:gz") as tf:
        for nm, body in [("b/manifest.json", b'{"schema_version":3}'), ("b/id_ed25519", b"secret")]:
            ti = tarfile.TarInfo(nm); ti.size = len(body)
            tf.addfile(ti, io.BytesIO(body))
    rv_cred = subprocess.run([v_sh, cred_tar], env=env, text=True, capture_output=True)
    assert rv_cred.returncode != 0, "Expected credential-file rejection!"

    # Simulated restore into clean dst_home (monitors.xml MUST be skipped by default!) + SHA-256 content match!
    rr = subprocess.run([os.path.join(extracted_root, "recovery/modules/restore-config.sh"), "--backup", tar_path, "--apply"], env=sa_env, text=True, capture_output=True, cwd=extracted_root)
    assert rr.returncode == 0, rr.stdout + rr.stderr
    def sha256(p): return hashlib.sha256(open(p, "rb").read()).hexdigest()
    assert sha256(os.path.join(dst_home, ".config/starship.toml")) == sha256(os.path.join(src_root, "configs/starship.toml"))
    assert sha256(os.path.join(dst_home, ".config/hellskitchen/hellskitchen.zsh")) == sha256(os.path.join(src_root, "configs/hellskitchen.zsh"))
    assert sha256(os.path.join(dst_home, ".local/share/org.gnome.Ptyxis/palettes/hellskitchen-graphite.palette")) == sha256(os.path.join(src_root, "configs/ptyxis-palettes/hellskitchen-graphite.palette"))
    assert sha256(os.path.join(dst_home, ".config/gtk-3.0/bookmarks")) == sha256(os.path.join(src_root, "configs/bookmarks"))
    assert sha256(os.path.join(dst_home, ".local/share/backgrounds/hellskitchen/wallpaper.png")) == sha256(os.path.join(src_root, "assets/wallpapers/wallpaper.png"))
    assert not os.path.exists(os.path.join(dst_home, ".config/monitors.xml")), "monitors.xml MUST NOT auto-restore!"
    assert not os.path.exists(os.path.join(dst_home, ".ssh/id_ed25519"))

    # Test G & H: Create NEW nested backup FROM the restored temp HOME (running extracted archive scripts!) & verify!
    r_nest = subprocess.run([os.path.join(extracted_root, "scripts/20-backup.sh"), "--apply"], env=sa_env, text=True, capture_output=True, cwd=extracted_root)
    assert r_nest.returncode == 0, r_nest.stdout + r_nest.stderr
    nest_tars = [os.path.join(sa_env["HELLSKITCHEN_BACKUP_ROOT"], f) for f in os.listdir(sa_env["HELLSKITCHEN_BACKUP_ROOT"]) if f.endswith(".tar.gz")]
    assert len(nest_tars) == 1
    rv_nest = subprocess.run([os.path.join(extracted_root, "scripts/20-backup-verify.sh"), nest_tars[0], "--allow-offline-dconf"], env=sa_env, text=True, capture_output=True, cwd=extracted_root)
    assert rv_nest.returncode == 0 and "FAIL=0" in rv_nest.stdout and "WARN=5" in rv_nest.stdout, rv_nest.stdout + rv_nest.stderr
    nest_mf = json.loads(subprocess.check_output(["tar", "-xOzf", nest_tars[0], f"{os.path.basename(nest_tars[0])[:-7]}/manifest.json"], text=True))
    assert nest_mf["config_sources"]["hellskitchen.zsh"]["source_kind"] == "live-home"
    assert nest_mf["config_sources"]["ptyxis-palette"]["source_kind"] == "live-home"

    # --- Phase 20B.2 Schema-Aware dconf Export Matrix (8 isolated fixture tests, ZERO live GNOME access!) ---
    def make_fixture(fname, dconf_meta, files_override, corrupt_manifest=False, drop_setup=False):
        out = os.path.join(td, fname)
        base_map = {}
        with tarfile.open(tar_path, "r:gz") as sf:
            for m in sf.getmembers():
                if m.isfile():
                    base_map[m.name] = (sf.extractfile(m).read(), m.mode)
        prefix = os.path.basename(stage_dir)
        # Ensure baseline required dconf entries exist
        for req_n in ("background", "shell-favorites", "shell-keybindings", "wm-keybindings", "dash-to-dock"):
            if f"{prefix}/dconf/{req_n}.ini" not in base_map:
                base_map[f"{prefix}/dconf/{req_n}.ini"] = (b"[/]\nkey=1\n", 0o644)
        for rel, content in files_override.items():
            full = f"{prefix}/{rel}"
            if content is None:
                base_map.pop(full, None)
            else:
                base_map[full] = (content, 0o644)
        if drop_setup:
            base_map.pop(f"{prefix}/recovery/setup.sh", None)
        if corrupt_manifest:
            base_map[f"{prefix}/manifest.json"] = (b"{NOT-VALID-JSON", 0o644)
        else:
            mf = json.loads(base_map[f"{prefix}/manifest.json"][0])
            mf["dconf_exports"] = dconf_meta
            base_map[f"{prefix}/manifest.json"] = (json.dumps(mf).encode(), 0o644)
        # Recompute inner SHA256SUMS
        sums = []
        for k in sorted(base_map.keys()):
            if k == f"{prefix}/SHA256SUMS": continue
            rel = k[len(prefix) + 1:]
            sums.append(f"{hashlib.sha256(base_map[k][0]).hexdigest()}  ./{rel}\n")
        base_map[f"{prefix}/SHA256SUMS"] = ("".join(sums).encode(), 0o600)
        with tarfile.open(out, "w:gz") as df:
            for k, (body, mode) in sorted(base_map.items()):
                ti = tarfile.TarInfo(k); ti.size = len(body); ti.mode = mode
                df.addfile(ti, io.BytesIO(body))
        open(out + ".sha256", "w").write(hashlib.sha256(open(out, "rb").read()).hexdigest() + f"  {fname}\n")
        return subprocess.run([v_sh, out], env=env, text=True, capture_output=True)

    base_meta = {
        "background":        {"schema_exists": True, "dconf_export_ok": True, "explicit_override_count": 1, "defaults_only": False, "effective_ref_file": None},
        "shell-favorites":   {"schema_exists": True, "dconf_export_ok": True, "explicit_override_count": 1, "defaults_only": False, "effective_ref_file": None},
        "shell-keybindings": {"schema_exists": True, "dconf_export_ok": True, "explicit_override_count": 1, "defaults_only": False, "effective_ref_file": None},
        "dash-to-dock":      {"schema_exists": True, "dconf_export_ok": True, "explicit_override_count": 1, "defaults_only": False, "effective_ref_file": None},
        "wm-keybindings":    {"schema_exists": True, "dconf_export_ok": True, "explicit_override_count": 0, "defaults_only": True,  "effective_ref_file": "dconf/effective/wm-keybindings.json"},
    }
    # 1. Valid default-only empty wm-keybindings.ini + effective ref -> PASS
    assert make_fixture("f1-defonly.tar.gz", base_meta, {"dconf/wm-keybindings.ini": b"", "dconf/effective/wm-keybindings.json": b'{"values":{"k":"v"}}'}).returncode == 0
    # 2. Valid explicit user overrides -> PASS
    m2 = json.loads(json.dumps(base_meta)); m2["wm-keybindings"].update({"explicit_override_count": 1, "defaults_only": False, "effective_ref_file": None})
    assert make_fixture("f2-override.tar.gz", m2, {"dconf/wm-keybindings.ini": b"[/]\nclose=['<Alt>F4']\n"}).returncode == 0
    # 3. Missing export file -> FAIL
    assert make_fixture("f3-missing.tar.gz", base_meta, {"dconf/wm-keybindings.ini": None}).returncode != 0
    # 4. Incorrect/missing schema -> FAIL
    m4 = json.loads(json.dumps(base_meta)); m4["wm-keybindings"]["schema_exists"] = False
    assert make_fixture("f4-badschema.tar.gz", m4, {"dconf/wm-keybindings.ini": b""}).returncode != 0
    # 5. Failed dconf command -> FAIL
    m5 = json.loads(json.dumps(base_meta)); m5["wm-keybindings"]["dconf_export_ok"] = False
    assert make_fixture("f5-dfail.tar.gz", m5, {"dconf/wm-keybindings.ini": b""}).returncode != 0
    # 6. Lost user overrides (empty file when explicit_override_count=1) -> FAIL
    assert make_fixture("f6-lost.tar.gz", m2, {"dconf/wm-keybindings.ini": b""}).returncode != 0
    # 7. Corrupted manifest -> FAIL
    assert make_fixture("f7-corrupt.tar.gz", base_meta, {}, corrupt_manifest=True).returncode != 0
    # 8. Missing required recovery dependency (recovery/setup.sh) -> FAIL
    assert make_fixture("f8-nodep.tar.gz", base_meta, {}, drop_setup=True).returncode != 0
PY

echo ""
echo "Note: Simulated recovery uses an isolated temp HOME — NOT a full fresh-Ubuntu reinstall test."
echo "SUMMARY: PASS=${PASS} FAIL=${FAIL}"
[[ "${FAIL}" -eq 0 ]]
