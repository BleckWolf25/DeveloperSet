<p align="center">
  <img src="https://img.shields.io/badge/DeveloperSet-Go%20%7C%20Cobra%20%7C%20Charm%20TUI-7D56F4?style=for-the-badge" alt="DeveloperSet Banner"/>
</p>

<h1 align="center">DeveloperSet</h1>

<p align="center">
  <b>Declarative, compiled, cross-platform developer environment manager.</b><br>
  <i>Dotfiles, folders, packages, and hooks—managed with style and power across Windows, macOS, and Linux.</i>
</p>

---

## 🚀 Quick Start

### One-Line Installers

**Unix (Linux & macOS):**

```sh
curl -fsSL https://raw.githubusercontent.com/BleckWolf25/DeveloperSet/main/install.sh | sh
```

**Windows (PowerShell):**

```powershell
iwr -useb https://raw.githubusercontent.com/BleckWolf25/DeveloperSet/main/install.ps1 | iex
```

---

## 🛠️ Usage Commands

```bash
# 1. Initialize interactive setup wizard (Charm TUI)
developerset init

# 2. Inspect configuration and system health
developerset check

# 3. Apply declarative configuration idempotently
developerset apply

# 4. Dry-run mode to preview changes
developerset apply --dry-run

# 5. Pull latest git repository changes and re-apply
developerset sync
```

---

## 📄 Declarative Configuration (`.developerset.toml`)

```toml
[meta]
version = "1.0"
name = "My Developer Environment"

[folders]
create = [
  "~/Projects/work",
  "~/Projects/personal",
  "~/.config/custom-tools"
]

[packages]
common = ["git", "neovim", "fzf", "ripgrep"]
windows = ["winget:Git.Git", "choco:fzf"]
macos = ["brew:neovim", "brew:fzf"]
linux = ["apt:ripgrep", "pacman:fzf"]

[dotfiles]
strategy = "symlink" # "symlink" or "copy"
backup = true

[[dotfiles.files]]
src = "config/zsh/.zshrc"
dst = "~/.zshrc"
os = ["macos", "linux"]

[[dotfiles.files]]
src = "config/git/.gitconfig"
dst = "~/.gitconfig"

[hooks]
post_apply = [
  "git submodule update --init --recursive"
]
```

---

## ✨ Key Architectural Highlights

- **Compiled & Zero Dependencies**: Built in **Go** for zero-runtime single binary deployment.
- **Charm TUI Styling**: Beautiful terminal interface powered by `lipgloss`, `huh`, and `bubbletea`.
- **Idempotency Engine**: Performs non-destructive checks before modifying directory trees, package installs, or dotlinks.
- **Cross-Platform Symlinking**: Safe symlinking with timestamped automated backups (`.bak.TIMESTAMP`) and Windows Junction (`mklink /J`) fallbacks.
- **Package Manager Router**: Unified router mapping `winget`, `choco`, `brew`, `apt`, `pacman`, and `dnf`.

---

## 🤝 Contributing & Security

Contributions are welcome! Please review our guidelines before submitting pull requests:

- [Contributing Guide](CONTRIBUTING.md)
- [Code of Conduct](CODE_OF_CONDUCT.md)
- [Security Policy](SECURITY.md)

Licensed under the [MIT License](LICENSE).
