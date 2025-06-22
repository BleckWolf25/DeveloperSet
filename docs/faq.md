# Frequently Asked Questions (FAQ)

## What is DeveloperSet?

DeveloperSet is a modular shell scripting toolkit for managing dotfiles, folders, and development tools with easy configuration and automation.

## How do I customize my setup?

Edit the config files in the `config/` directory (`dotfiles.json`, `folders.json`, `tools.json`). You can enable/disable items, set variables, and add pre/post setup hooks.

## How do I add my own dotfiles or folders?

- Add entries to the relevant section in `dotfiles.json` or `folders.json`.
- Set `enabled` to `true` for items you want to manage.
- Use the `purpose` field in `folders.json` to describe new folders.

## Can I skip certain dotfiles or folders?

Yes! Set `"enabled": false` for any item you want to skip.

## How do I run the setup scripts?

Use the provided shell scripts in the `setup/` directory, such as `bootstrap.sh`, `dotfiles_linker.sh`, or `folder_creator.sh`.

## What if I want to run custom commands before or after setup?

Specify `pre_setup_hook` and `post_setup_hook` in your config files. These should be paths to executable scripts.

## How do I contribute?

See the `CONTRIBUTING.md` file in the project root for guidelines.

## Where can I report issues or ask for help?

Open an issue on the project repository or start a discussion.

## Is there a code of conduct?

Yes! Please read `CODE_OF_CONDUCT.md` before contributing.
