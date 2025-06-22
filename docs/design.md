# DeveloperSet — Design Document

---

## 1. Overview

**DeveloperSet** is a macOS-focused developer environment automation tool designed to streamline and standardize the setup of development workspace folders, permissions, and configurations. Its goal is to reduce friction for developers by:

* Creating organized project folder structures
* Applying secure and consistent permissions
* Preventing iCloud sync conflicts
* Facilitating multi-language and multi-project setups
* Enabling modular customization via config files and templates
* Making shell scripting easier on MacOS

---

## 2. Goals and Objectives

| Goal                       | Description                                                                                |
| -------------------------- | ------------------------------------------------------------------------------------------ |
| Simplify environment setup | Automate folder creation and setup with zero manual overhead                               |
| Enforce permissions        | Apply secure and standardized read/write/execute permissions                               |
| Avoid cloud conflicts      | Automatically disable iCloud syncing for developer folders                                 |
| Provide flexibility        | Allow users to customize folder structures and tooling configurations via JSON files       |
| Modularity & Extensibility | Designed for easy extension with scripts, templates, and integration with package managers |
| Cross-language support     | Support common developer languages and workflows                                           |
| User-friendly interface    | Clear, colorized CLI with dry-run, verbose modes, and helpful feedback                     |

---

## 3. Architecture

### 3.1 Components

| Component          | Description                                                                                |
| ------------------ | ------------------------------------------------------------------------------------------ |
| **Config Files**   | JSON files (`config/folders.json`, `config/tools.json`) define folder structures and tools |
| **Setup Scripts**  | Shell scripts (`setup/folder_creator.sh`, `setup/permissions.sh`) perform setup and config |
| **Core Utilities** | Shared shell functions and logging utilities in `core/utils.sh` for consistent output      |
| **Templates**      | Starter project templates for various languages in `tech-templates/`                       |
| **Bootstrapper**   | Master script (`install.sh` or `setup/bootstrap.sh`) orchestrates full environment setup   |

---

### 3.2 Flow Diagram

```mermaid
flowchart TD
    A[Start: User runs install.sh] --> B[Parse config/folders.json]
    B --> C[Create folder structure]
    C --> D[Apply permissions & disable iCloud]
    D --> E[Setup language toolchains & dotfiles (optional)]
    E --> F[Create starter project templates (optional)]
    F --> G[Finish: Ready to code!]
```

---

## 4. Configuration Files

### 4.1 `folders.json`

* Defines root folder and subfolders
* Supports optional metadata: `"purpose"`, `"permissions"`, `"tags"`

**Example:**

```json
{
  "root": "~/Programming",
  "structure": {
    "global": { "purpose": "Shared tools and scripts" },
    "personal": { "purpose": "Personal projects" },
    "work": { "purpose": "Work-related projects" },
    "freelance": { "purpose": "Contract projects" },
    "sandbox": { "purpose": "Experimental code" },
    "archive": { "purpose": "Archived projects" }
  }
}
```

---

### 4.2 Future Configs

* `tools.json`: Specify tool versions (`node`, `python`, `rust`, etc.)
* `dotfiles.json`: Manage symlinks for user configs (`.zshrc`, `.gitconfig`)

---

## 5. Scripts and Utilities

### 5.1 `folder_creator.sh`

* Reads `folders.json`
* Creates directories with safe permissions
* Calls `permissions.sh` for each folder
* Supports CLI flags: `--dry-run`, `--verbose`

### 5.2 `permissions.sh`

* Applies restrictive permissions (default `700`)
* Disables iCloud syncing via `.nosync` and extended attributes

### 5.3 `utils.sh`

* Centralized Logging functions (colorized output, timestamps)
* Centralized Error handling and recovery helpers
* Centralized Path and environment utilities

---

## 6. Permissions and Security

* Use macOS best practices for permission settings
* Avoid overly permissive modes (`777` forbidden)
* Prevent iCloud sync conflicts on dev folders
* Keep all sensitive configs local and secure

---

## 7. Extensibility and Customization

* Modular design: users can add/modify `folders.json`
* Add custom scripts in `setup/` or `core/`
* Language-specific project templates in `tech-templates/`
* Optional integration with package managers (Homebrew, NPM, etc.)
* Possible GUI or interactive CLI future

---

## 8. User Experience

* Simple CLI commands
* Clear feedback and color-coded logs
* Dry-run mode for safe preview
* Verbose mode for debugging
* Easy setup: minimal dependencies (`jq`, `bash`)
* Setups most-used tools for all developers (homebrew)

---

## 9. Roadmap & Future Enhancements

| Phase | Features/Tasks                                  |
| ----- | ----------------------------------------------- |
| 1     | Basic folder creation & permission handling     |
| 2     | Toolchain and dotfiles bootstrap                |
| 3     | Project templates & language environment setup  |
| 4     | Interactive CLI with prompts and config editing |
| 5     | Multi-OS support and external drive handling    |
| 6     | GUI frontend and integration with IDEs          |

---

## 10. Dependencies

* Bash 4+ (macOS default)
* `jq` — JSON parsing (`brew install jq`)
* Optional: `direnv`, `asdf`, `pyenv`, `nvm` (for language env management)

---

## 11. Licensing & Contribution

* Open source [MIT](/LICENSE)
* Contributions via pull requests
* Issue tracking and feature requests encouraged

---

## 12. Contact & Support

* Project GitHub repository (TBD)
* Developer community channels
* Documentation & FAQ (in `docs/` folder)
