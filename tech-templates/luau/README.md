# Luau Project Template

This is a basic Luau project template. It is beginner-friendly and follows common conventions.

This README was generated from DeveloperSet Project, which helps developers to program on macOS and reduce the amount of time spent.

## Structure
- `src/` — Source files
    - `client/ ` - Client (player) / StarterPlayer Code
    - `gui/` - GUI / StarterGUI Code
    - `server/` - Server / ServerScriptService Code
    - `serverStorage` - Server Storage / ServerStorage Code
    - `shared` - Shared storage / ReplicatedStorage shared Code
    - `workspace` - Workspace Code
- `.aftman.toml` - Aftman toolchain manager (if needed)
- `.foreman.toml` - Foreman toolchain manager (alternative)
- `.luarc.json` - Lua Language Server configuration
- `.stylua.toml` - StyLua formatter configuration
- `.selene.toml` - Selene linter configuration

## Usage
- Setup your environment:
    - Install toolchain manager (choose one):
    ```bash
        # For Aftman
        cargo install aftman
        aftman install

        # For Foreman
        cargo install foreman
        foreman install
    ```
- Format code: 
```bash
stylua src/ tests/
```

- Lint code: 
```bash
selene src/ tests/
```
