# C & C++ Development Guide — HellsKitchen OS

**Installed Compiler:** `gcc` / `g++ 15.2.0` · **Debugger:** `gdb 17.1` · **Build Tools:** `make 4.4.1`, `cmake 4.2.3`, `ninja 1.13.2`, `pkg-config 2.5.1`

## Verified Standards
- **C17:** `-std=c17` (`__STDC_VERSION__ = 201710L`)
- **C++17:** `-std=c++17` (`201703L`)
- **C++20:** `-std=c++20` (`202002L`)
- **C++23:** `-std=c++23` (`202302L`)

## Quick Workflows
- **C17 / C++20 Makefile (`c-basic`, `cpp-basic`):**
  ```bash
  make debug      # -g -O0 + strict warnings (-Wall -Wextra -Wpedantic -Wshadow)
  make release    # -O2 -DNDEBUG
  gdb ./app       # Debug with symbols
  ```
- **CMake + Ninja (`cpp-cmake`):**
  ```bash
  cmake -S . -B build-debug -G Ninja -DCMAKE_BUILD_TYPE=Debug
  cmake --build build-debug
  ```
- **Competitive Programming (`competitive-programming`):**
  ```bash
  make run        # Compiles with -fsanitize=address,undefined and runs < input.txt
  make release    # Clean -O2 build
  ```
