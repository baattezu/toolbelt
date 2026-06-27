# Engineering Toolbelt 🛠️

A modular, lightweight personal environment consisting of shell modules, aliases, ergonomic configurations, and cheatsheets. Designed to be highly portable, safe, and completely transparent, it does not permanently modify any system configurations.

## Architecture & Conventions

* **No System Mutations**: The toolbelt is loaded entirely in-memory for the current shell session. It leaves `~/.bashrc`, `~/.zshrc`, and `~/.profile` untouched.
* **POSIX & Shell Compatibility**: Core helpers use standard shell primitives to run seamlessly on macOS, Ubuntu, and Debian systems.
* **On-Demand Loading**: You can choose to load all modules or source a single script directly.

---

## Directory Structure

```
toolbelt/
├── README.md            # Repository overview & usage instructions
├── bootstrap.sh         # Loads all modules and runs dependency check
├── install.sh           # Safe installer for missing terminal utilities
├── modules/             # Modulations containing shell logic
│   ├── core.sh          # Logger colors, command validation, confirmations
│   ├── docker.sh        # Docker wrappers and dps/dlogs/dfollow utilities
│   ├── git.sh           # Guarded push, interactive checkout, visual logs
│   ├── linux.sh         # System process finding, log tailing, and modern-tool fallbacks
│   ├── aws.sh           # AWS connection profile mappings (SSH/SCP)
│   └── postgres.sh      # PostgreSQL client connections, listings, and dumps
├── config/              # Configuration files
│   ├── tmux.conf        # Ergonomic prefix map and layout styling
│   └── gitconfig        # Clean color parameters and safe default configs
├── docs/                # Cheatsheets and reference guides
│   ├── docker.md
│   ├── linux.md
│   ├── network.md
│   ├── aws.md
│   ├── postgres.md
│   └── git.md
└── examples/            # Reference scripts and code setups
```

---

## Quickstart

To load the toolbelt into your active terminal session, run:

```bash
git clone https://github.com/your-username/toolbelt.git
cd toolbelt
source bootstrap.sh
```

To list all loaded shortcuts and descriptions at any point, type:
```bash
tb-help
```

---

## Optional Tools Installation

The toolbelt includes checks for modern CLI replacements (like `eza`, `bat`, `fzf`, `rg`). To inspect what you are missing and install them automatically, execute:

```bash
./install.sh
```
*(Supports macOS Homebrew and Debian/Ubuntu APT).*

---

## Verification & Tests

To check if all functions are working correctly, run these verification steps:

1. **Colors & Logging**: `tb_info "Checking colors"` (should print blue prefixed output).
2. **Interactive checkout**: Type `gco` inside a git repository (uses `fzf` to list branches if available).
3. **Protected branch check**: Switch to your `main` or `master` branch and run `gp` (should prompt you before attempting a push).
4. **Interactive shell fallback**: Run `dex <active-container>` (should try to load `bash` then fallback to `sh` if unavailable).
