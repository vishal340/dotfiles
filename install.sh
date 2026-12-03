#!/usr/bin/env bash
set -euo pipefail

say() {
  printf '\n==> %s\n' "$*"
}

command_exists() {
  command -v "$1" >/dev/null 2>&1
}

install_system_packages() {
  if [[ "$(uname -s)" == "Darwin" ]]; then
    if ! command_exists brew; then
      echo "Homebrew is required to install the zsh prerequisites. Install it from https://brew.sh and rerun this script." >&2
      exit 1
    fi

    say "Installing zsh and command-line tools with Homebrew"
    brew install zsh git curl fzf ranger eza neovim direnv python@3.12 go rust nvm
    mkdir -p "$HOME/.nvm"
    return
  fi

  if command_exists apt-get; then
    say "Installing zsh and command-line tools with apt"
    sudo apt-get update
    sudo apt-get install -y zsh git curl fzf ranger eza neovim direnv python3 golang-go cargo rustc libnotify-bin
  elif command_exists dnf; then
    say "Installing zsh and command-line tools with dnf"
    sudo dnf install -y zsh git curl fzf ranger eza neovim direnv python3 golang cargo rust libnotify
  elif command_exists pacman; then
    say "Installing zsh and command-line tools with pacman"
    sudo pacman -Sy --needed --noconfirm zsh git curl fzf ranger eza neovim direnv python go cargo rust libnotify
  else
    echo "Unsupported platform: install zsh, git, curl, fzf, ranger, eza, neovim, direnv, Python, Go, and Rust/Cargo with your package manager, then rerun this script." >&2
    exit 1
  fi
}

install_oh_my_zsh() {
  if [[ ! -d "$HOME/.oh-my-zsh" ]]; then
    say "Installing Oh My Zsh"
    RUNZSH=no CHSH=no KEEP_ZSHRC=yes \
      sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
  else
    say "Oh My Zsh is already installed"
  fi
}

install_plugin() {
  local plugin_name="$1"
  local plugin_url="$2"
  local plugin_dir="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/$plugin_name"

  if [[ ! -d "$plugin_dir" ]]; then
    say "Installing Oh My Zsh plugin: $plugin_name"
    git clone --depth=1 "$plugin_url" "$plugin_dir"
  else
    say "Oh My Zsh plugin is already installed: $plugin_name"
  fi
}

install_system_packages
install_oh_my_zsh
install_plugin zsh-completions https://github.com/zsh-users/zsh-completions.git
install_plugin fzf-tab https://github.com/Aloxaf/fzf-tab.git

say "Prerequisites installed. Review your .zshrc for host-specific settings before starting zsh."
printf '%s\n' \
  "The .zshrc also references personal resources that this script cannot provision generically:" \
  "  - ~/.avante_gemini, ~/Downloads/Spark, and ~/Downloads/vcpkg" \
  "  - Databricks CLI profiles, eos-update, and the USB mount setup" \
  "On macOS, nvm is installed by Homebrew; on Linux, configure/load nvm separately if needed."
