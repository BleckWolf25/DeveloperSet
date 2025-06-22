#!/opt/homebrew/bin/bash

# DeveloperSet - Dotfiles Linker
# version: 1.0
# author: BleckWolf25
# license: MIT
# contributors:
# This script links and manages dotfiles as described in config/dotfiles.json
# Usage: ./dotfiles_linker.sh

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$SCRIPT_DIR/.."
CONFIG_FILE="$PROJECT_ROOT/config/dotfiles.json"

source "$PROJECT_ROOT/core/logger.sh"
source "$PROJECT_ROOT/core/utils.sh"
source "$PROJECT_ROOT/core/paths.sh"

if [[ ! -f "$CONFIG_FILE" ]]; then
  log_error "Dotfiles config not found: $CONFIG_FILE"
  exit 1
fi

DOTFILES_DIR=$(jq -r '.dotfiles_directory' "$CONFIG_FILE" | sed "s|~|$HOME|")
BACKUP_DIR=$(jq -r '.backup_directory' "$CONFIG_FILE" | sed "s|~|$HOME|")
LINKING_STRATEGY=$(jq -r '.linking_strategy' "$CONFIG_FILE")
# shellcheck disable=SC2034 # CONFLICT_RESOLUTION is parsed for future use, currently unused
CONFLICT_RESOLUTION=$(jq -r '.conflict_resolution' "$CONFIG_FILE")

# Create directories if needed
mkdir -p "$DOTFILES_DIR" "$BACKUP_DIR"

log_section "Dotfiles Linking"

# Load pre-setup hook if specified
PRE_HOOK=$(jq -r '.pre_setup_hook // empty' "$CONFIG_FILE" | sed "s|~|$HOME|")
if [[ -n "$PRE_HOOK" && -x "$PRE_HOOK" ]]; then
  log_info "Running pre-setup hook: $PRE_HOOK"
  "$PRE_HOOK"
fi

# Load global variables for template substitution
GLOBAL_VARS_JSON=$(jq -c '.global_variables // {}' "$CONFIG_FILE")

# Loop through all dotfiles groups
jq -r '.files | to_entries[] | .key' "$CONFIG_FILE" | while read -r group || [[ -n "$group" ]]; do
  # Skip empty groups
  [[ -z "$group" ]] && continue

  # Skip if group doesn't exist or is empty
  if ! jq -e ".files[\"$group\"]" "$CONFIG_FILE" >/dev/null 2>&1; then
    log_info "Skipping missing or empty group: $group"
    continue
  fi

  jq -r ".files[\"$group\"] | to_entries[] | .key" "$CONFIG_FILE" | while read -r dotfile || [[ -n "$dotfile" ]]; do
    # Skip empty dotfile entries
    [[ -z "$dotfile" ]] && continue

    ENABLED=$(jq -r ".files[\"$group\"][\"$dotfile\"].enabled // true" "$CONFIG_FILE")
    if [[ "$ENABLED" != "true" ]]; then
      log_info "Skipping $dotfile (disabled in config)"
      continue
    fi

    DOTFILE_INFO=$(jq -r ".files[\"$group\"][\"$dotfile\"]" "$CONFIG_FILE")
    SOURCE_REL=$(jq -r ".files[\"$group\"][\"$dotfile\"].source // empty" "$CONFIG_FILE")
    TARGET=$(jq -r ".files[\"$group\"][\"$dotfile\"].target // empty" "$CONFIG_FILE")
    BACKUP=$(jq -r ".files[\"$group\"][\"$dotfile\"].backup // false" "$CONFIG_FILE")
    # shellcheck disable=SC2034 # REQUIRED is parsed for future use, currently unused
    REQUIRED=$(jq -r ".files[\"$group\"][\"$dotfile\"].required // false" "$CONFIG_FILE")
    TEMPLATE=$(jq -r ".files[\"$group\"][\"$dotfile\"].template // false" "$CONFIG_FILE")

    # Load local variables for template substitution
    LOCAL_VARS_JSON=$(jq -c ".files[\"$group\"][\"$dotfile\"].variables // {}" "$CONFIG_FILE")

    # Expand ~ in target
    TARGET_PATH=$(expand_path "$TARGET")
    SOURCE_PATH="$DOTFILES_DIR/$SOURCE_REL"

    # Create parent directories if needed
    if [[ "$TARGET_PATH" == *"/"* ]]; then
      PARENT_DIR=$(dirname "$TARGET_PATH")
      mkdir -p "$PARENT_DIR"
    fi

    # Backup if exists
    if [[ -e "$TARGET_PATH" && "$BACKUP" == "true" ]]; then
      TS=$(date +%Y%m%d_%H%M%S)
      mv "$TARGET_PATH" "$BACKUP_DIR/$(basename "$TARGET_PATH").$TS.bak"
      log_info "Backed up $TARGET_PATH to $BACKUP_DIR"
    fi

    # If template, perform variable substitution
    if [[ "$TEMPLATE" == "true" ]]; then
      # Collect variables for this template, merge with global
      VARS_JSON=$(jq -c -n \
        --arg g "$GLOBAL_VARS_JSON" \
        --arg l "$LOCAL_VARS_JSON" \
        '($g | fromjson) * ($l | fromjson)')
      TMP_FILE=$(mktemp)
      cp "$SOURCE_PATH" "$TMP_FILE"

      # For each variable, prompt if needed
      for var in $(echo "$VARS_JSON" | jq -r 'keys[]'); do
        value=$(echo "$VARS_JSON" | jq -r ".[\"$var\"]")

        # If value is null or empty, check interactive_prompts
        if [[ -z "$value" || "$value" == "null" ]]; then
          # Find prompt config
          PROMPT_CFG=$(jq -c ".interactive_prompts | to_entries[] | select(.value.variable==\"$var\") | .value" "$CONFIG_FILE")
          if [[ -n "$PROMPT_CFG" ]]; then
            prompt=$(echo "$PROMPT_CFG" | jq -r '.prompt')
            # shellcheck disable=SC2034 # required is parsed for future use, currently unused
            required=$(echo "$PROMPT_CFG" | jq -r '.required')
            validation=$(echo "$PROMPT_CFG" | jq -r '.validation // ""')
            default_val=$(echo "$PROMPT_CFG" | jq -r '.default // ""')
            prompt_input "$prompt" value "$validation" "$default_val"
          else
            prompt_input "Enter value for $var:" value "" ""
          fi
        fi

        # Substitute variable in template (simple {{VAR}} replacement)
        sed -i '' "s|{{${var}}}|${value}|g" "$TMP_FILE"
      done

      # Copy processed template to target
      if [[ "$LINKING_STRATEGY" == "symlink" ]]; then
        ln -sf "$SOURCE_PATH" "$TARGET_PATH"
        log_success "Generated and symlinked template $SOURCE_PATH → $TARGET_PATH"
      else
        cp "$TMP_FILE" "$TARGET_PATH"
        log_success "Generated and copied template $SOURCE_PATH → $TARGET_PATH"
      fi
      rm "$TMP_FILE"
    else
      # Link or copy as before
      if [[ "$LINKING_STRATEGY" == "symlink" ]]; then
        ln -sf "$SOURCE_PATH" "$TARGET_PATH"
        log_success "Symlinked $SOURCE_PATH → $TARGET_PATH"
      else
        cp "$SOURCE_PATH" "$TARGET_PATH"
        log_success "Copied $SOURCE_PATH → $TARGET_PATH"
      fi
    fi
  done
done

# Run post-setup hook if specified
POST_HOOK=$(jq -r '.post_setup_hook // empty' "$CONFIG_FILE" | sed "s|~|$HOME|")
if [[ -n "$POST_HOOK" && -x "$POST_HOOK" ]]; then
  log_info "Running post-setup hook: $POST_HOOK"
  "$POST_HOOK"
fi
