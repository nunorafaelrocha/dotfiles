SHELL := /bin/bash
DOTFILES := $(shell pwd)
HOMEBREW_PREFIX := $(or $(shell /opt/homebrew/bin/brew --prefix 2>/dev/null),$(shell /usr/local/bin/brew --prefix 2>/dev/null),$(if $(filter arm%,$(shell uname -m)),/opt/homebrew,/usr/local))

# Require Xcode Command Line Tools
ifeq ($(shell xcode-select -p 2>/dev/null),)
  $(error Xcode Command Line Tools not found. Install with: xcode-select --install)
endif

# Colors
BLUE   := \033[00;34m
GREEN  := \033[00;32m
RED    := \033[0;31m
YELLOW := \033[0;33m
RESET  := \033[0m

define INFO
	@printf "  [ $(BLUE)..$(RESET) ] $(1)\n"
endef

define OK
	@printf "  [ $(GREEN)OK$(RESET) ] $(1)\n"
endef

define FAIL
	@printf "  [$(RED)FAIL$(RESET)] $(1)\n"
endef

define BANNER
	@echo ""
	@echo ""
	@echo "██████╗  ██████╗ ████████╗███████╗██╗██╗     ███████╗███████╗"
	@echo "██╔══██╗██╔═══██╗╚══██╔══╝██╔════╝██║██║     ██╔════╝██╔════╝"
	@echo "██║  ██║██║   ██║   ██║   █████╗  ██║██║     █████╗  ███████╗"
	@echo "██║  ██║██║   ██║   ██║   ██╔══╝  ██║██║     ██╔══╝  ╚════██║"
	@echo "██████╔╝╚██████╔╝   ██║   ██║     ██║███████╗███████╗███████║"
	@echo "╚═════╝  ╚═════╝    ╚═╝   ╚═╝     ╚═╝╚══════╝╚══════╝╚══════╝"
	@echo "                                                             "
	@echo "██████╗ ██╗   ██╗    ███╗   ██╗██╗   ██╗███╗   ██╗ ██████╗   "
	@echo "██╔══██╗╚██╗ ██╔╝    ████╗  ██║██║   ██║████╗  ██║██╔═══██╗  "
	@echo "██████╔╝ ╚████╔╝     ██╔██╗ ██║██║   ██║██╔██╗ ██║██║   ██║  "
	@echo "██╔══██╗  ╚██╔╝      ██║╚██╗██║██║   ██║██║╚██╗██║██║   ██║  "
	@echo "██████╔╝   ██║       ██║ ╚████║╚██████╔╝██║ ╚████║╚██████╔╝  "
	@echo "╚═════╝    ╚═╝       ╚═╝  ╚═══╝ ╚═════╝ ╚═╝  ╚═══╝ ╚═════╝   "
	@echo ""
	@echo ""
endef

.PHONY: all link brew native-installs node python vim macos hostname gitsetup signing clean help

all: ## Full install
	@$(MAKE) --no-print-directory banner
	@$(MAKE) --no-print-directory link
	@$(MAKE) --no-print-directory brew
	@$(MAKE) --no-print-directory gitsetup
	@$(MAKE) --no-print-directory signing
	@$(MAKE) --no-print-directory node
	@$(MAKE) --no-print-directory python
	@$(MAKE) --no-print-directory native-installs
	@$(MAKE) --no-print-directory vim
	@$(MAKE) --no-print-directory hostname
	@$(MAKE) --no-print-directory macos
	@echo ""
	@printf "  $(GREEN)Installation completed! Have fun! 🔥$(RESET)\n"
	@echo ""

banner:
	$(BANNER)
	@printf "  $(GREEN)Here we go! 🚀$(RESET)\n"
	@echo ""

help: ## Show targets
	$(BANNER)
	@echo "  Usage: make [target]"
	@echo ""
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "    %-12s %s\n", $$1, $$2}'
	@echo ""

link: ## Create symlinks and directories
	$(call INFO,Creating directories...)
	@mkdir -p $(HOME)/workspace
	@mkdir -p $(HOME)/.local/bin
	@mkdir -p -m 700 $(HOME)/.ssh
	@if [ -e $(HOME)/.ssh/config ] && [ ! -L $(HOME)/.ssh/config ]; then \
		backup="$(HOME)/.ssh/config.backup.$$(date +%Y%m%d%H%M%S)"; \
		mv $(HOME)/.ssh/config "$$backup" && \
		printf "  [ $(YELLOW)!!$(RESET) ] Existing SSH config moved to $$backup\n"; \
	fi
	$(call INFO,Creating symlinks...)
	@ln -sf $(DOTFILES)/zshrc $(HOME)/.zshrc
	@ln -sf $(DOTFILES)/git/gitconfig $(HOME)/.gitconfig
	@ln -sf $(DOTFILES)/git/gitignore $(HOME)/.gitignore
	@ln -sf $(DOTFILES)/git/gitmessage $(HOME)/.gitmessage
	@ln -sf $(DOTFILES)/ssh/config $(HOME)/.ssh/config
	@ln -sf $(DOTFILES)/vim/vimrc $(HOME)/.vimrc
	@ln -sf $(DOTFILES)/vim/vimrc.bundles $(HOME)/.vimrc.bundles
	@ln -sf $(DOTFILES)/macos/hushlogin $(HOME)/.hushlogin
	$(call OK,Symlinks created)

brew: ## Install Homebrew packages
	$(call INFO,Installing Homebrew packages...)
	@command -v brew >/dev/null || /bin/bash -c "$$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
	@$(HOMEBREW_PREFIX)/bin/brew bundle --file $(DOTFILES)/Brewfile
	$(call OK,Homebrew packages installed)

node: ## Install Node.js via n
	$(call INFO,Installing Node.js...)
	@N_PREFIX=$(HOME)/.n $(HOMEBREW_PREFIX)/bin/n latest
	$(call OK,Node.js installed)

python: ## Install Python via pyenv
	$(call INFO,Installing Python...)
	@$(HOMEBREW_PREFIX)/bin/pyenv install -s 3.13
	@$(HOMEBREW_PREFIX)/bin/pyenv global 3.13
	$(call OK,Python 3.13 installed)

native-installs: ## Run native shell installers
	$(call INFO,Running native installers...)
	@$(DOTFILES)/native-installs.sh
	$(call OK,Native installers completed)

vim: ## Install vim plugins
	$(call INFO,Installing Vim plugins...)
	@test -f $(HOME)/.vim/autoload/plug.vim || \
		curl -fLo $(HOME)/.vim/autoload/plug.vim --create-dirs \
		https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim
	@vim +PlugInstall +qa
	$(call OK,Vim plugins installed)

macos: ## Apply macOS defaults
	$(call INFO,Applying macOS defaults...)
	@$(DOTFILES)/macos/defaults.sh
	$(call OK,macOS defaults applied. Some changes require logout/restart.)

hostname: ## Set computer name
ifeq ($(CI),true)
	@printf "  [ $(YELLOW)SKIP$(RESET) ] hostname (CI environment)\n"
else
	$(call INFO,Setting computer name...)
	@read -p "  Enter computer name: " name; \
		if [ -z "$$name" ]; then printf "  [$(RED)FAIL$(RESET)] No name provided\n"; exit 1; fi; \
		if echo "$$name" | grep -qvE '^[a-zA-Z0-9-]+$$'; then printf "  [$(RED)FAIL$(RESET)] Name must be alphanumeric with hyphens only\n"; exit 1; fi; \
		sudo scutil --set ComputerName "$$name"; \
		sudo scutil --set HostName "$$name"; \
		sudo scutil --set LocalHostName "$$name"; \
		sudo defaults write /Library/Preferences/SystemConfiguration/com.apple.smb.server NetBIOSName -string "$$name"
	$(call OK,Computer name set)
endif

gitsetup: ## Configure git identity
ifeq ($(CI),true)
	@printf "  [ $(YELLOW)SKIP$(RESET) ] gitsetup (CI environment)\n"
else
	$(call INFO,Setting up git identity...)
	@test -f $(HOME)/.gitconfig.local && \
		printf "  [ $(GREEN)OK$(RESET) ] gitconfig.local already exists. Skipping.\n" || \
		(read -p "  Git name: " name; read -p "  Git email: " email; \
		sed -e "s/AUTHORNAME/$$name/g" -e "s/AUTHOREMAIL/$$email/g" \
		$(DOTFILES)/git/gitconfig.local.example > $(HOME)/.gitconfig.local && \
		printf "  [ $(GREEN)OK$(RESET) ] Git identity configured\n")
	$(call INFO,Setting up GitHub CLI...)
	@$(HOMEBREW_PREFIX)/bin/gh auth status &>/dev/null && printf "  [ $(GREEN)OK$(RESET) ] GitHub CLI already authenticated\n" || $(HOMEBREW_PREFIX)/bin/gh auth login
	@$(HOMEBREW_PREFIX)/bin/gh auth setup-git
endif

signing: ## Configure commit signing with 1Password
ifeq ($(CI),true)
	@printf "  [ $(YELLOW)SKIP$(RESET) ] signing (CI environment)\n"
else
	$(call INFO,Setting up commit signing...)
	@config="$(HOME)/.gitconfig.local"; \
		if git config -f "$$config" user.signingkey >/dev/null 2>&1; then \
			printf "  [ $(GREEN)OK$(RESET) ] Signing key already configured. Skipping.\n"; exit 0; fi; \
		email=$$(git config -f "$$config" user.email); \
		if [ -z "$$email" ]; then printf "  [$(RED)FAIL$(RESET)] No git email found. Run make gitsetup first.\n"; exit 1; fi; \
		echo "  Copy your SSH public key from 1Password, or leave empty to skip."; \
		read -r -p "  SSH public key: " type key comment; \
		if [ -z "$$type" ]; then printf "  [ $(YELLOW)SKIP$(RESET) ] Run make signing when your key is ready\n"; exit 0; fi; \
		if ! echo "$$type $$key" | ssh-keygen -l -f - >/dev/null 2>&1; then printf "  [$(RED)FAIL$(RESET)] Not a valid SSH public key\n"; exit 1; fi; \
		mkdir -p -m 700 $(HOME)/.ssh && \
		echo "$$email $$type $$key" >> $(HOME)/.ssh/allowed_signers && \
		git config -f "$$config" user.signingkey "$$type $$key" && \
		git config -f "$$config" commit.gpgsign true && \
		git config -f "$$config" tag.gpgsign true && \
		printf "  [ $(GREEN)OK$(RESET) ] Commit signing configured. Add the key to GitHub as a signing key.\n"
endif

clean: ## Remove symlinks
	$(call INFO,Removing symlinks...)
	@rm -f $(HOME)/.zshrc $(HOME)/.gitconfig $(HOME)/.gitignore \
		$(HOME)/.gitmessage $(HOME)/.vimrc $(HOME)/.vimrc.bundles \
		$(HOME)/.hushlogin
	@if [ -L $(HOME)/.ssh/config ]; then rm -f $(HOME)/.ssh/config; fi
	$(call OK,Symlinks removed)
