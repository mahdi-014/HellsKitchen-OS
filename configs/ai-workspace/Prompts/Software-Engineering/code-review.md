# Code Review Prompt

Review the following `git diff` or code snippet critically as a senior engineer.

- **Context / PR goal:** [Describe]
- **Diff / code:** [Paste — redact any secrets!]

Focus on:
1. Bugs, logic errors, and unhandled edge cases
2. Security issues (injection, auth, secrets, unsafe commands)
3. Performance or memory regressions
4. Clarity, naming, and maintainability
5. Concrete minimal fixes grouped by severity (**Must Fix** / **Should Fix** / **Nit**)
