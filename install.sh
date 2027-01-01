#!/usr/bin/env bash
# Installs this Neovim setup on a Mac:
#
#   curl -fsSL https://raw.githubusercontent.com/NovakVed/nvim/main/install.sh | bash
#
# Safe to run again: it updates the config and only installs what is missing.
# An existing, different Neovim config is moved to ~/.config/nvim.backup-<date>, never deleted.
# Existing Ghostty settings are kept the same way, next to the new ones.
set -euo pipefail

REPO_SLUG="NovakVed/nvim"
REPO_URL="${NVIM_CONFIG_REPO:-https://github.com/$REPO_SLUG.git}"
CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}/nvim"
LOG="${XDG_STATE_HOME:-$HOME/.local/state}/nvim/install.log"

step() { printf '\n\033[1;34m==>\033[0m \033[1m%s\033[0m\n' "$1"; }
info() { printf '    %s\n' "$1"; }
fail() {
  printf '\n\033[1;31mStopped:\033[0m %s\n' "$1" >&2
  exit 1
}
have() { command -v "$1" >/dev/null 2>&1; }

check_mac() {
  [ "$(uname -s)" = "Darwin" ] || fail "this script only supports macOS."
}

find_homebrew() {
  local brew
  for brew in "$(command -v brew || true)" /opt/homebrew/bin/brew /usr/local/bin/brew; do
    if [ -n "$brew" ] && [ -x "$brew" ]; then
      echo "$brew"
      return
    fi
  done
}

setup_homebrew() {
  step "Homebrew"
  local brew line
  brew="$(find_homebrew)"
  if [ -z "$brew" ]; then
    info "Installing it (this asks for your Mac password)."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)" </dev/tty
    brew="$(find_homebrew)"
    [ -n "$brew" ] || fail "Homebrew did not install."
    # New terminals only find Homebrew's programs (nvim too) with this line.
    line="eval \"\$($brew shellenv)\""
    grep -qsF "$line" "$HOME/.zprofile" || printf '\n%s\n' "$line" >>"$HOME/.zprofile"
  fi
  eval "$("$brew" shellenv)"
  xcode-select -p >/dev/null 2>&1 || fail "Apple's command line tools are missing. Run 'xcode-select --install', then run this again."
  info "Ready."
}

# install_tool <command> <Homebrew formula>
install_tool() {
  if have "$1"; then
    info "$1 is already installed."
  else
    info "Installing $1."
    brew install --quiet "$2" </dev/null
  fi
}

neovim_is_new_enough() {
  nvim --headless -u NONE -c 'if !has("nvim-0.13") | cquit | endif' -c 'quit' </dev/null >/dev/null 2>&1
}

python_is_new_enough() {
  have python3 && python3 -c 'import sys; sys.exit(sys.version_info < (3, 10))' </dev/null >/dev/null 2>&1
}

font_is_installed() {
  local font
  for font in "$HOME/Library/Fonts"/JetBrainsMonoNerdFont* /Library/Fonts/JetBrainsMonoNerdFont*; do
    if [ -e "$font" ]; then return 0; fi
  done
  return 1
}

install_tools() {
  step "Programs"
  install_tool git git
  install_tool nvim neovim
  install_tool rg ripgrep
  install_tool fd fd
  install_tool fzf fzf
  install_tool lazygit lazygit
  install_tool tree-sitter tree-sitter-cli
  install_tool uv uv

  if ! neovim_is_new_enough; then
    info "Neovim is older than 0.13, upgrading it."
    brew upgrade neovim </dev/null || brew install neovim </dev/null || true
    neovim_is_new_enough || fail "Neovim 0.13 or newer is needed, but 'nvim' is $(nvim --version | head -1) at $(command -v nvim)."
  fi

  if ! python_is_new_enough; then
    info "Installing a current Python (the Python tools need 3.10 or newer)."
    brew install --quiet python3 </dev/null
  fi

  if font_is_installed; then
    info "JetBrainsMono Nerd Font is already installed."
  else
    info "Installing JetBrainsMono Nerd Font (icons)."
    brew install --quiet --cask font-jetbrains-mono-nerd-font </dev/null ||
      info "The font did not install; icons may show as boxes until you add a Nerd Font."
  fi
}

is_this_repo() {
  local url
  url="$(git -C "$CONFIG" remote get-url origin 2>/dev/null)" || return 1
  case "${url%.git}" in
    "${REPO_URL%.git}" | *[/:]"$REPO_SLUG") return 0 ;;
    *) return 1 ;;
  esac
}

get_config() {
  step "Config"
  if [ -d "$CONFIG/.git" ] && is_this_repo; then
    git -C "$CONFIG" pull --ff-only --quiet </dev/null ||
      fail "could not update $CONFIG. Commit your local changes there, or undo plugin updates with 'git -C $CONFIG checkout lazy-lock.json', then run this again."
    info "Updated $CONFIG."
    return
  fi
  # Download first, so a failed download never leaves you without a config.
  local download backup
  mkdir -p "$(dirname "$CONFIG")"
  download="$(mktemp -d "$CONFIG.download-XXXXXX")"
  if ! git clone --quiet "$REPO_URL" "$download" </dev/null; then
    rm -rf "$download"
    fail "could not download $REPO_URL. Your current config was not touched."
  fi
  if [ -e "$CONFIG" ] || [ -L "$CONFIG" ]; then
    backup="$CONFIG.backup-$(date +%Y%m%d-%H%M%S)"
    mv "$CONFIG" "$backup"
    info "Moved your old config to $backup."
  fi
  mv "$download" "$CONFIG"
  chmod 755 "$CONFIG"
  info "Downloaded to $CONFIG."
}

# Ghostty reads this file last, so nothing else can override it. A link keeps it the same file as in the repository.
link_ghostty_settings() {
  step "Ghostty settings"
  local folder="$HOME/Library/Application Support/com.mitchellh.ghostty"
  local settings="$CONFIG/ghostty/config.ghostty" link="$folder/config.ghostty" old backup
  for old in "$folder/config" "$link"; do
    if { [ -e "$old" ] || [ -L "$old" ]; } && ! [ "$old" -ef "$settings" ]; then
      backup="$old.backup-$(date +%Y%m%d-%H%M%S)"
      mv "$old" "$backup"
      info "Moved your old settings to $backup."
    fi
  done
  if ! [ "$link" -ef "$settings" ]; then
    mkdir -p "$folder"
    ln -s "$settings" "$link"
  fi
  info "Linked to $settings."
  if ! [ -d /Applications/Ghostty.app ] && ! [ -d "$HOME/Applications/Ghostty.app" ]; then
    info "Ghostty itself is not installed. Get it with: brew install --cask ghostty"
  fi
}

install_plugins() {
  step "Plugins (the exact versions from lazy-lock.json)"
  local lock="$CONFIG/lazy-lock.json" wanted
  mkdir -p "$(dirname "$LOG")"
  wanted="$(cat "$lock")"
  # Installing a new plugin rewrites the lockfile with the versions that are on this computer now.
  # So install first, put the lockfile back, and only then move every plugin to its locked version.
  nvim --headless +qa </dev/null >"$LOG" 2>&1 || true
  printf '%s\n' "$wanted" >"$lock"
  nvim --headless "+Lazy! restore" +qa </dev/null >>"$LOG" 2>&1 || fail "plugins did not install. Details: $LOG"
  printf '%s\n' "$wanted" >"$lock"
  info "Installed."
}

finish_and_check() {
  step "Language tools and final check (a few minutes the first time)"
  nvim --headless -c "luafile $CONFIG/scripts/check.lua" </dev/null 2>>"$LOG" ||
    fail "something is missing, see the lines marked with ✗ above. Details: $LOG"
}

main() {
  check_mac
  setup_homebrew
  install_tools
  get_config
  link_ghostty_settings
  install_plugins
  finish_and_check

  step "Done"
  info "Start it with: nvim"
  info "Set your terminal font to 'JetBrainsMono Nerd Font' if icons look wrong."
  have claude || info "Optional: install the Claude Code command to use the Claude keys (<space>a)."
}

main "$@"
