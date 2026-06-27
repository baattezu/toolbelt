# Git Operations & Shortcuts Cheatsheet 🐙

A reference card for branch checkouts, status reports, log graphs, and commit workflows.

## Daily Shortcuts Reference

| Shortcut | Description | Real Git Command |
|---|---|---|
| `gs` | Concise status with branch name | `git status -sb` |
| `gb` | Detailed branch details and trackings | `git branch -vv` |
| `gl` | Visual pretty commit graph log | `git log --graph --oneline --decorate ...` |
| `lg` | Launch interactive Git TUI | `lazygit` |

---

## Interactive Checkout

* **Branch list with autocomplete (fzf)**:
  * Simply run:
    ```bash
    gco
    ```
  * Allows interactive search over local and origin tracking branches using fuzzy matching.

---

## Commits & Pushes

* **Commit Prompt Fallback**:
  ```bash
  gc "My commit message"
  # or simply:
  gc
  ```
  *(Prompts for a message if none is provided, preventing error exit).*

* **Protected Branch push guard**:
  ```bash
  gp
  ```
  *(Intercepts push if active branch is `main`, `master`, or `production` to prevent accidental deployments).*
