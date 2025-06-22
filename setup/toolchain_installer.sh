#!/opt/homebrew/bin/bash

# DeveloperSet - Toolchain Installer
# version: 1.0
# author: BleckWolf25
# license: MIT
# contributors:
# Installs language toolchains and global packages as defined in config/tools.json
# Usage: ./toolchain_installer.sh

set -euo pipefail
IFS=$'\n\t'

# Script configuration
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly SCRIPT_DIR
readonly PROJECT_ROOT="$SCRIPT_DIR/.."
readonly CONFIG_FILE="$PROJECT_ROOT/config/tools.json"
readonly LOCKFILE="/tmp/toolchain_installer.lock"
readonly MAX_RETRIES=3
readonly TIMEOUT=30

# Source utilities with error handling
for util_file in logger.sh utils.sh paths.sh; do
  if [[ -f "$PROJECT_ROOT/core/$util_file" ]]; then
    # shellcheck source=/dev/null
    source "$PROJECT_ROOT/core/$util_file"
  else
    echo "ERROR: Required utility file $util_file not found" >&2
    exit 1
  fi
done

# Cleanup function for proper exit handling
cleanup() {
  local exit_code=$?
  [[ -f "$LOCKFILE" ]] && rm -f "$LOCKFILE"
  exit $exit_code
}
trap cleanup EXIT INT TERM

# Prevent concurrent runs
create_lockfile() {
  if ! (
    set -C
    echo $$ >"$LOCKFILE"
  ) 2>/dev/null; then
    log_error "Another instance is already running (PID: $(cat "$LOCKFILE" 2>/dev/null || echo 'unknown'))"
    exit 1
  fi
}

# Check jq version
if ! command -v jq >/dev/null 2>&1; then
  log_error "'jq' is required. Install with 'brew install jq'."
  exit 1
fi
JQ_VERSION=$(jq --version | cut -d- -f2)
if [[ "$(echo -e "$JQ_VERSION\n1.6" | sort -V | head -n1)" != "1.6" ]]; then
  log_error "jq >= 1.6 is required. Please upgrade with 'brew install jq' or 'brew upgrade jq'."
  exit 1
fi

# Validate JSON configuration structure
validate_config() {
  local config_file="$1"

  if ! jq empty "$config_file" 2>/dev/null; then
    fatal "Invalid JSON in configuration file: $config_file"
  fi

  # Check required top-level keys
  local required_keys=("language_managers" "package_managers")
  for key in "${required_keys[@]}"; do
    if ! jq -e ".$key" "$config_file" >/dev/null 2>&1; then
      log_warning "Missing recommended configuration section: $key"
    fi
  done
}

# Retry mechanism for network operations
retry_command() {
  local -r cmd="$1"
  local -r description="$2"
  local attempt=1

  while ((attempt <= MAX_RETRIES)); do
    log_info "Attempting $description (try $attempt/$MAX_RETRIES)"

    if timeout "$TIMEOUT" bash -c "$cmd"; then
      log_success "$description completed successfully"
      return 0
    fi

    if ((attempt < MAX_RETRIES)); then
      local wait_time=$((attempt * 2))
      log_warning "$description failed, retrying in ${wait_time}s..."
      sleep "$wait_time"
    fi

    ((attempt++))
  done

  log_error "$description failed after $MAX_RETRIES attempts"
  return 1
}

# Node.js installation with modern practices
install_nodejs() {
  local -r node_config=$(jq -r '.language_managers.node // empty' "$CONFIG_FILE")
  [[ -z "$node_config" ]] && {
    log_info "Node.js not configured, skipping"
    return 0
  }

  local -r manager=$(echo "$node_config" | jq -r '.manager // "nvm"')
  local -r version=$(echo "$node_config" | jq -r '.default // "lts/*"')

  case "$manager" in
  "nvm")
    install_nodejs_nvm "$version"
    ;;
  "fnm")
    install_nodejs_fnm "$version"
    ;;
  *)
    log_error "Unsupported Node.js manager: $manager"
    return 1
    ;;
  esac
}

install_nodejs_nvm() {
  local -r version="$1"

  if ! command_exists nvm; then
    log_step "Installing NVM (Node Version Manager)"
    local -r nvm_install_script="https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.7/install.sh"

    retry_command "curl -fsSL '$nvm_install_script' | bash" "NVM installation"

    # Source NVM for current session
    export NVM_DIR="$HOME/.nvm"
    # shellcheck source=/dev/null
    [[ -s "$NVM_DIR/nvm.sh" ]] && source "$NVM_DIR/nvm.sh"
  fi

  log_step "Installing Node.js $version"
  nvm install "$version"
  nvm use "$version"

  # Install global packages
  local packages
  packages=$(jq -r '.package_managers.npm.global_packages[]? // empty' "$CONFIG_FILE")

  if [[ -n "$packages" ]]; then
    while IFS= read -r pkg; do
      [[ -n "$pkg" ]] && {
        log_step "Installing global npm package: $pkg"
        npm install -g "$pkg" || log_warning "Failed to install $pkg"
      }
    done <<<"$packages"
  fi
}

# Fast Node Manager (alternative to NVM)
install_nodejs_fnm() {
  local -r version="$1"

  if ! command_exists fnm; then
    log_step "Installing FNM (Fast Node Manager)"
    retry_command "curl -fsSL https://fnm.vercel.app/install | bash" "FNM installation"

    # Source FNM for current session
    export PATH="$HOME/.local/share/fnm:$PATH"
    eval "$(fnm env --use-on-cd)"
  fi

  log_step "Installing Node.js $version with FNM"
  fnm install "$version"
  fnm use "$version"
  fnm default "$version"
}

# Python installation
install_python() {
  local -r python_config=$(jq -r '.language_managers.python // empty' "$CONFIG_FILE")
  [[ -z "$python_config" ]] && {
    log_info "Python not configured, skipping"
    return 0
  }

  local -r manager=$(echo "$python_config" | jq -r '.manager // "pyenv"')
  local -r version=$(echo "$python_config" | jq -r '.default // "3.12.3"')

  if [[ "$manager" == "pyenv" ]]; then
    install_python_pyenv "$version"
  else
    log_error "Unsupported Python manager: $manager"
    return 1
  fi
}

install_python_pyenv() {
  local -r version="$1"

  if ! command_exists pyenv; then
    log_step "Installing pyenv"
    retry_command "curl -fsSL https://pyenv.run | bash" "pyenv installation"

    # Add to PATH for current session
    export PYENV_ROOT="$HOME/.pyenv"
    export PATH="$PYENV_ROOT/bin:$PATH"
    eval "$(pyenv init --path)"
    eval "$(pyenv init -)"
  fi

  log_step "Installing Python $version"
  pyenv install -s "$version"
  pyenv global "$version"

  # Upgrade pip and install global packages
  pip install --upgrade pip

  local packages
  packages=$(jq -r '.package_managers.pip.global_packages[]? // empty' "$CONFIG_FILE")

  if [[ -n "$packages" ]]; then
    while IFS= read -r pkg; do
      [[ -n "$pkg" ]] && {
        log_step "Installing global pip package: $pkg"
        pip install --upgrade "$pkg" || log_warning "Failed to install $pkg"
      }
    done <<<"$packages"
  fi
}

# Rust installation
install_rust() {
  local -r rust_config=$(jq -r '.language_managers.rust // empty' "$CONFIG_FILE")
  [[ -z "$rust_config" ]] && {
    log_info "Rust not configured, skipping"
    return 0
  }

  local -r manager=$(echo "$rust_config" | jq -r '.manager // "rustup"')
  local -r toolchain=$(echo "$rust_config" | jq -r '.default // "stable"')

  if [[ "$manager" != "rustup" ]]; then
    log_error "Unsupported Rust manager: $manager"
    return 1
  fi

  if ! command_exists rustup; then
    log_step "Installing rustup (Rust toolchain manager)"
    retry_command "curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y --no-modify-path" "rustup installation"

    # Source cargo environment
    # shellcheck source=/dev/null
    source "$HOME/.cargo/env"
  fi

  log_step "Installing Rust toolchain: $toolchain"
  rustup toolchain install "$toolchain"
  rustup default "$toolchain"

  # Install components
  local components
  components=$(jq -r '.language_managers.rust.components[]? // empty' "$CONFIG_FILE")

  if [[ -n "$components" ]]; then
    while IFS= read -r component; do
      [[ -n "$component" ]] && {
        log_step "Installing Rust component: $component"
        rustup component add "$component" || log_warning "Failed to install component: $component"
      }
    done <<<"$components"
  fi

  # Install global packages (cargo crates)
  local crates
  crates=$(jq -r '.package_managers.cargo.global_packages[]? // empty' "$CONFIG_FILE")

  if [[ -n "$crates" ]]; then
    while IFS= read -r crate; do
      [[ -n "$crate" ]] && {
        log_step "Installing global cargo crate: $crate"
        cargo install "$crate" || log_warning "Failed to install crate: $crate"
      }
    done <<<"$crates"
  fi
}

# Homebrew installation
install_homebrew() {
  local -r brew_config=$(jq -r '.package_managers.homebrew // empty' "$CONFIG_FILE")
  [[ -z "$brew_config" ]] && {
    log_info "Homebrew not configured, skipping"
    return 0
  }

  if ! command_exists brew; then
    log_step "Installing Homebrew"
    retry_command 'NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"' "Homebrew installation"

    # Add to PATH for current session
    if [[ -x "/opt/homebrew/bin/brew" ]]; then
      eval "$(/opt/homebrew/bin/brew shellenv)"
    elif [[ -x "/usr/local/bin/brew" ]]; then
      eval "$(/usr/local/bin/brew shellenv)"
    fi
  fi

  if [[ $EUID -eq 0 ]]; then
    log_error "Cannot run Homebrew as root. Please run without sudo."
    return 1
  fi

  # Update if auto_update is enabled
  if [[ "$(echo "$brew_config" | jq -r '.auto_update // false')" == "true" ]]; then
    log_step "Updating Homebrew"
    brew update || log_warn "Failed to update Homebrew"
  fi

  # Install formulae
  local formulae
  formulae=$(echo "$brew_config" | jq -r '.packages[]? // empty')

  if [[ -n "$formulae" ]]; then
    while IFS= read -r formula; do
      if [[ -n "$formula" ]] && ! brew list "$formula" &>/dev/null; then
        log_step "Installing Homebrew formula: $formula"
        brew install "$formula" || log_warning "Failed to install formula: $formula"
      fi
    done <<<"$formulae"
  fi

  # Install casks
  local casks
  casks=$(jq -r '.development_tools.editors.vscode.install_method == "cask" | if . then "visual-studio-code" else empty end, .development_tools.terminal.iterm2.install_method == "cask" | if . then "iterm2" else empty end, .development_tools.docker.install_method == "cask" | if . then .development_tools.docker.package_name else empty end' "$CONFIG_FILE")

  if [[ -n "$casks" ]]; then
    while IFS= read -r cask; do
      if [[ -n "$cask" ]] && ! brew list --cask "$cask" &>/dev/null; then
        log_step "Installing Homebrew cask: $cask"
        brew install --cask "$cask" || log_warning "Failed to install cask: $cask"
      fi
    done <<<"$casks"
  fi
}

# Run pre/post setup hooks if they exist
run_hook() {
  local -r hook_type="$1"
  local -r hook_script=$(jq -r ".${hook_type}_setup_hook // empty" "$CONFIG_FILE")

  if [[ -n "$hook_script" && -f "$hook_script" ]]; then
    log_step "Running $hook_type setup hook: $hook_script"
    if bash "$hook_script"; then
      log_success "$hook_type hook completed successfully"
    else
      log_warning "$hook_type hook failed (exit code: $?)"
    fi
  fi
}

# Main execution function
main() {
  create_lockfile

  log_section "DeveloperSet Toolchain Installer v1.0"

  # Validate configuration file
  if [[ ! -f "$CONFIG_FILE" ]]; then
    fatal "Configuration file not found: $CONFIG_FILE"
  fi

  validate_config "$CONFIG_FILE"

  # Run pre-setup hook
  run_hook "pre"

  # Install components in order
  local -r install_order=$(jq -r '.installation_order[]? // empty' "$CONFIG_FILE")

  if [[ -n "$install_order" ]]; then
    while IFS= read -r component; do
      case "$component" in
      "homebrew" | "package_managers")
        install_homebrew
        ;;
      "language_managers")
        install_nodejs
        install_python
        install_rust
        ;;
      *)
        log_info "Skipping unknown component: $component"
        ;;
      esac
    done <<<"$install_order"
  else
    # Default installation order
    install_homebrew
    install_nodejs
    install_python
    install_rust
  fi

  # Run post-setup hook
  run_hook "post"

  log_success "All toolchains installed and configured successfully!"
  log_info "Please restart your shell or run 'source ~/.zshrc' to apply changes"
}

# Execute main function
main "$@"
