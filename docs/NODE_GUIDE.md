# Node.js, JavaScript & TypeScript Guide — HellsKitchen OS

**Selected Strategy:** Single clean strategy — **official Ubuntu `26.04/resolute` `nodejs 22.22.1 LTS` + `npm 9.2.0`** (zero competing version managers!).

## Tradeoff Note
- **Ubuntu APT (`nodejs 22 LTS` + `npm 9.2`):** Simple, signed security updates, zero third-party repos. *Tradeoff:* Debian's `npm` splits dependencies into ~380 small `node-*` packages (`0` removals, ~180–260 MB total).
- **Alternative (if ever needed later):** A single version manager like `fnm` or `nvm` gives newer `npm 10/11` and multi-Node switching — only adopt if a project specifically requires Node 24+ or a different major version (do **not** mix both).

## Strict Local-Only Dependency Rule
**Never** run `sudo npm install -g` for `react`, `vite`, `next`, `typescript`, `eslint`, `prettier`, or `express`.

## Creating Modern Web Projects (On Demand)
- **TypeScript locally inside a template:**
  ```bash
  npm install -D typescript @types/node
  npm run build && npm start
  ```
- **React (Vite) — when actually needed:**
  ```bash
  cd ~/Development/Web
  npm create vite@latest my-react-app -- --template react-ts
  ```
- **Next.js — when actually needed:**
  ```bash
  cd ~/Development/Web
  npx create-next-app@latest my-next-app --ts
  ```
