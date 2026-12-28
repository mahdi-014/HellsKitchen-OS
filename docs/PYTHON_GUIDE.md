# Python Development Guide — HellsKitchen OS

**System Interpreter:** `/usr/bin/python3` (`3.14.4`) — **never replace or remove it.**  
**Isolation Rule:** Always use project-local `.venv/` (or `uv`). **Never** run `sudo pip install` or `--break-system-packages`.

---

## Standard `.venv` Workflow
```bash
python3 -m venv .venv
source .venv/bin/activate
python main.py
python -m unittest -v
pip install <pkg>          # Strictly inside active .venv!
deactivate
```
*(Starship automatically shows `py <version> (.venv)` when active!)*

---

## `uv` Upstream Option *(Separate User Approval — Not in Ubuntu 26.04 APT)*
`uv` is unavailable in official Ubuntu `26.04/resolute` APT. If you want `uv` later:
1. Visit https://github.com/astral-sh/uv/releases (official Astral repo).
2. Download `uv-x86_64-unknown-linux-gnu.tar.gz` **and** its matching `.sha256` checksum file.
3. Verify checksum locally:
   ```bash
   sha256sum -c uv-x86_64-unknown-linux-gnu.tar.gz.sha256
   ```
4. Extract `uv` and `uvx` into `~/.local/bin/` (do **not** run unreviewed `curl | sh` installers).

## Future Machine Learning Projects
Create a dedicated `.venv` / `uv` environment per ML project (`mkdir ~/Development/AI/my-ml && ...`). Prefer cloud GPUs (Colab/Kaggle) for training — the i7-10510U has no discrete GPU.
