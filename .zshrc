# Shared by the Mac and couch-gaming (Linux). OS-specific bits are guarded below.

# Powerlevel10k instant prompt. Keep near the top.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi
# Silence p10k's "console output during init" warning in IDE terminals.
typeset -g POWERLEVEL9K_INSTANT_PROMPT=quiet

is_mac()   { [[ $OSTYPE == darwin* ]] }
is_linux() { [[ $OSTYPE == linux* ]] }

# ── Oh My Zsh ────────────────────────────────────────────────────────────────
export ZSH="$HOME/.oh-my-zsh"
# Keep completion cache out of $HOME. Must be set BEFORE oh-my-zsh runs compinit.
export ZSH_COMPDUMP="$HOME/.cache/zsh/zcompdump-${ZSH_VERSION}"
[[ -d "$HOME/.cache/zsh" ]] || mkdir -p "$HOME/.cache/zsh"

# Extra completion dirs, added before oh-my-zsh's single compinit.
is_mac && fpath=("$HOME/.docker/completions" /opt/homebrew/share/zsh-completions $fpath)

ZSH_THEME="powerlevel10k/powerlevel10k"
plugins=(git)
source $ZSH/oh-my-zsh.sh

# ── PATH ─────────────────────────────────────────────────────────────────────
if is_mac; then
  export PATH="$HOME/.antigravity/antigravity/bin:$PATH"
  export PATH="$HOME/.antigravity-ide/antigravity-ide/bin:$PATH"
  export PATH="/opt/homebrew/opt/ruby/bin:$PATH"
fi
is_linux && export PATH="$PATH:$HOME/.lmstudio/bin"
# User-local binaries (claude, cw, graphify)
export PATH="$HOME/.local/bin:$PATH"

# ── Aliases ──────────────────────────────────────────────────────────────────
alias python='python3'
is_mac && alias brewski='brew update && brew upgrade && brew autoremove && brew cleanup; brew doctor'

# Plain `claude` is the personal account; work keeps its own login, history and memory.
alias claude-work='CLAUDE_CONFIG_DIR=$HOME/.claude-work claude'

# ── Remote workspace (Mac side) ──────────────────────────────────────────────
if is_mac; then
  # couch            → attach to the tmux workspace on couch-gaming (personal session)
  # couch Acme  → attach straight to that org's session
  couch() { ssh -t couch-gaming "~/.local/bin/ws up >/dev/null; tmux -u attach -t '=${1:-personal}'"; }
  # (tmux -u: ssh passes no locale, and without one tmux draws symbols as underscores)
  # fwd 3000 [8080…] → forward localhost ports from couch-gaming over the shared SSH link
  fwd()   { ssh -O check couch-gaming 2>/dev/null || ssh -fNT couch-gaming; for p in "$@"; do ssh -O forward -L "${p}:localhost:${p}" couch-gaming && echo "localhost:${p} → couch-gaming:${p}"; done; }
  unfwd() { for p in "$@"; do ssh -O cancel -L "${p}:localhost:${p}" couch-gaming; done; }
fi

# ── Misc ─────────────────────────────────────────────────────────────────────
export GPG_TTY=$(tty)

# History out of $HOME, shared across shells.
export HISTFILE="$HOME/.cache/zsh/history"
export HISTSIZE=10000
export SAVEHIST=10000
setopt SHARE_HISTORY HIST_IGNORE_DUPS HIST_IGNORE_SPACE

# Autosuggestions (fish-style ghost text)
for f in /opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh \
         /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh; do
  [[ -r $f ]] && source $f && break
done

# Terminal title = current folder name only. Inside tmux on the server, show host too.
function set_win_title() {
  if [[ -n $SSH_CONNECTION && -z $TMUX ]]; then print -Pn "\e]0;%m: %1~\a"
  else print -Pn "\e]0;%1~\a"; fi
}
precmd_functions+=(set_win_title)

# Prompt config
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh
