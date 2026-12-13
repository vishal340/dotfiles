#!/usr/bin/env bash
set -euo pipefail

say() {
  printf '\n==> %s\n' "$*"
}

command_exists() {
  command -v "$1" >/dev/null 2>&1
}

if [[ "$(uname -s)" != "Darwin" ]]; then
  echo "This install.sh is for macOS only." >&2
  exit 1
fi

if ! command_exists brew; then
  echo "Homebrew is required. Install it from https://brew.sh and rerun this script." >&2
  exit 1
fi

say "Installing zsh and command-line tools with Homebrew"
brew install zsh git curl fzf ranger eza neovim direnv python@3.12 go rust nvm
brew install --cask kitty
mkdir -p "$HOME/.nvm"

if [[ ! -d "$HOME/.oh-my-zsh" ]]; then
  say "Installing Oh My Zsh"
  RUNZSH=no CHSH=no KEEP_ZSHRC=yes \
    sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
else
  say "Oh My Zsh is already installed"
fi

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

install_plugin zsh-completions https://github.com/zsh-users/zsh-completions.git
install_plugin fzf-tab https://github.com/Aloxaf/fzf-tab.git

link_config() {
  local source_file="$1"
  local target_file="$2"

  mkdir -p "$(dirname "$target_file")"
  if [[ -e "$target_file" || -L "$target_file" ]]; then
    if [[ "$(readlink "$target_file" 2>/dev/null || true)" == "$source_file" ]]; then
      say "Already linked: $target_file"
      return
    fi
    local backup="${target_file}.backup-$(date +%Y%m%d-%H%M%S)"
    mv "$target_file" "$backup"
    say "Backed up existing file: $target_file -> $backup"
  fi

  ln -s "$source_file" "$target_file"
  say "Linked: $target_file -> $source_file"
}

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
link_config "$SCRIPT_DIR/.zshrc" "$HOME/.zshrc"
link_config "$SCRIPT_DIR/.gitconfig" "$HOME/.gitconfig"
link_config "$SCRIPT_DIR/kitty/kitty.conf" "$HOME/.config/kitty/kitty.conf"

mkdir -p "$HOME/.config/ranger"
link_config "$SCRIPT_DIR/ranger/rc.conf" "$HOME/.config/ranger/rc.conf"
link_config "$SCRIPT_DIR/ranger/rifle.conf" "$HOME/.config/ranger/rifle.conf"
link_config "$SCRIPT_DIR/ranger/commands.py" "$HOME/.config/ranger/commands.py"
link_config "$SCRIPT_DIR/ranger/commands_full.py" "$HOME/.config/ranger/commands_full.py"
link_config "$SCRIPT_DIR/ranger/scope.sh" "$HOME/.config/ranger/scope.sh"

say "Setup complete. Review your linked .zshrc for host-specific settings before starting zsh."
printf '%s\n' \
  "The .zshrc also references personal resources that this script cannot provision generically:" \
  "  - ~/.avante_gemini, ~/Downloads/Spark, and ~/Downloads/vcpkg" \
  "  - Databricks CLI profiles, eos-update, and the USB mount setup"
