#!/usr/bin/env bash
# install.sh — link these dotfiles into $HOME and install what they need.
# Safe to re-run. Anything it would overwrite goes to ~/.dotfiles-backup/<time>/.
#   ./install.sh            Mac or Linux, detected
#   ./install.sh --links    only (re)create the symlinks
set -euo pipefail
DOT="$(cd "$(dirname "$0")" && pwd)"
OS=$(uname -s)
BACKUP="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"

skip() {
  case $1 in
    README.md|docs/*|install.sh|Brewfile|linux/*|macos/*|.gitignore) return 0;;
    .config/ghostty/*|.hammerspoon/*|.ssh/config.d/*) [[ $OS != Darwin ]];;
    *) return 1;;
  esac
}

link_all() {
  ( cd "$DOT" && git ls-files ) | while read -r f; do
    skip "$f" && continue
    local dst="$HOME/$f"
    mkdir -p "$(dirname "$dst")"
    if [[ $dst -ef $DOT/$f ]]; then continue; fi   # already linked (stow or us)
    if [[ -e $dst || -L $dst ]]; then mkdir -p "$BACKUP/$(dirname "$f")"; mv "$dst" "$BACKUP/$f"; fi
    ln -s "$DOT/$f" "$dst" && echo "linked ~/$f"
  done
  # Claude hooks into every account's config dir, too.
  for cfg in "$HOME"/.claude-*/; do
    [[ -d $cfg ]] || continue
    mkdir -p "$cfg/hooks"; ln -sfn "$DOT/.claude/hooks/caveman-statusline.sh" "$cfg/hooks/caveman-statusline.sh"
  done
  if [[ $OS == Darwin ]]; then
    mkdir -p ~/.ssh && chmod 700 ~/.ssh && touch ~/.ssh/config
    grep -q '^Include config.d/\*' ~/.ssh/config || { printf 'Include config.d/*\n\n' | cat - ~/.ssh/config > ~/.ssh/config.new && mv ~/.ssh/config.new ~/.ssh/config; }
    chmod 600 ~/.ssh/config
  fi
}

omz() {
  [[ -d ~/.oh-my-zsh ]] || RUNZSH=no KEEP_ZSHRC=yes sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
  local p10k="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/themes/powerlevel10k"
  [[ -d $p10k ]] || git clone --depth=1 https://github.com/romkatv/powerlevel10k.git "$p10k"
}

mac() {
  command -v brew >/dev/null || die "install Homebrew first: https://brew.sh"
  brew bundle --no-upgrade --file "$DOT/Brewfile"
  omz
  swift "$DOT/macos/default-terminal.swift" || true
  echo
  echo "Mac done. Open Ghostty, and give Hammerspoon Accessibility access when it asks."
}

linux() {
  local pkgs; mapfile -t pkgs < "$DOT/linux/packages.txt"
  rpm -q "${pkgs[@]}" >/dev/null || sudo dnf install -y "${pkgs[@]}"
  omz
  [[ $(getent passwd "$USER" | cut -d: -f7) == */zsh ]] || sudo usermod -s /usr/bin/zsh "$USER"
  command -v claude >/dev/null || curl -fsSL https://claude.ai/install.sh | bash

  # Keep user services running with nobody logged in. Sleep is left to the desktop's
  # own power settings; set "When inactive: do nothing" there.
  [[ $(loginctl show-user "$USER" -p Linger --value) == yes ]] || sudo loginctl enable-linger "$USER"

  mkdir -p ~/coding ~/.config/systemd/user
  ln -sfn "$DOT/linux/systemd/ws-tmux.service" ~/.config/systemd/user/ws-tmux.service
  systemctl --user daemon-reload
  systemctl --user enable ws-tmux.service
  echo
  echo "Linux done. Next: ws new-org personal personal; ws login work; ws new-org <Org> work"
}

die() { echo "install: $*" >&2; exit 1; }

link_all
[[ ${1:-} == --links ]] && exit 0
case $OS in Darwin) mac;; Linux) linux;; *) die "unsupported OS $OS";; esac
