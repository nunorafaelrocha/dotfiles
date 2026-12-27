<div align="center">
  <img src="logo.jpg" alt="Dotfiles" height="300px">
</div>

# 🚀 Nuno's Dotfiles

Your dotfiles are how you personalize your system. These are mine. 😎

## Prerequisites

- macOS with Xcode Command Line Tools (`xcode-select --install`)

## Install

```sh
git clone https://github.com/nunorafaelrocha/dotfiles ~/.dotfiles
cd ~/.dotfiles
make
```

## Usage

```sh
make help      # Show all targets
make link      # Create symlinks
make brew      # Install Homebrew packages
make node      # Install Node.js via n
make python          # Install Python via pyenv
make native-installs # Run native shell installers
make vim             # Install vim plugins
make macos     # Apply macOS defaults
make gitsetup  # Configure git identity
make signing   # Configure commit signing with 1Password
make clean     # Remove symlinks
```

## Structure

```
Makefile              # The installer
Brewfile              # Homebrew packages
native-installs.sh    # Native shell installers (e.g., Claude Code)
zshrc                 # All shell config (PATH, env, prompt, aliases, functions)
git/                  # Git configuration
ssh/                  # SSH client configuration
vim/                  # Vim configuration
macos/                # macOS defaults and hushlogin
```

## Customization

- Edit `zshrc` for shell config (aliases, PATH, functions, etc.)
- Edit `Brewfile` for packages
- Use `~/.localrc` for private env vars and secrets
- Run `make gitsetup` to configure git identity (stored in `~/.gitconfig.local`, outside the repo)
- Use `~/.ssh/config.local` for private or machine-specific SSH hosts

## SSH and commit signing

Private SSH keys stay in 1Password; they are never written to the repo or to disk.

1. Sign in to 1Password and turn on **Settings > Developer > SSH Agent**. Skip its "Edit Automatically" button: `make link` already sets up `~/.ssh/config`.
2. Run `make signing` and paste the public key to use on this machine.
3. The first time you use a key, add it to GitHub as a **signing key**.

For a second identity on the same machine, see the `includeIf` example in `git/gitconfig.local.example`.
