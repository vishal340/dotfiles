# macOS dotfiles

This branch contains configuration for macOS:

- Zsh with Oh My Zsh
- Neovim
- Kitty
- Ranger
- Git
- Personal shell aliases and helper scripts

## Install

Install the dotfiles on macOS with:

```sh
git clone https://github.com/vishal340/dotfiles.git
cd dotfiles
git switch mac
./install.sh
```

The installer uses Homebrew to install Zsh and command-line tools, installs Oh My Zsh and the Zsh plugins used by `.zshrc`, and links supported configuration files into your home directory. Existing files are backed up with a timestamp before they are replaced.

## Requirements

- macOS
- [Homebrew](https://brew.sh)
- Git

The installer does not manage secrets or machine-specific resources. `.zshrc` may need to be edited before use because it references files such as `~/.avante_gemini`, `~/Downloads/Spark`, and `~/Downloads/vcpkg`, as well as Databricks profiles and host-specific shell aliases.
