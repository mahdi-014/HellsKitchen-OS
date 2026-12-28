# Programming Cheatsheet — HellsKitchen OS

## C / C++
```bash
make debug && gdb ./app     # Compile with symbols & debug
make release                # Optimized -O2 build
cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=Debug && cmake --build build
```

## Python
```bash
python3 -m venv .venv && source .venv/bin/activate
python -m unittest -v
deactivate
```

## Node.js / JS / TS
```bash
node file.js                # Run script
node --watch src/server.js  # Auto-reload dev server (built into Node 22!)
npm install -D <pkg>        # Local dev dependency
```

## SQLite3 (File-Based SQL)
```bash
sqlite3 app.db ".tables"
sqlite3 app.db "SELECT * FROM users LIMIT 10;"
sqlite3 app.db ".schema"
```

## Quick Project Scaffolding
```bash
/home/mahdi/Ubuntu-Setup/scripts/new-project.sh <type> <name> --with-agents
```
*(Types: `c`, `cpp`, `cpp-cmake`, `cp`, `python`, `python-uv`, `javascript`, `typescript`, `node`)*

## Git & Search Synergy
```bash
git st | git diff | git lg | git unstage <file>
rg "pattern" | bat file.py | z <project> | btop
```
