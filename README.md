# dotfiles

One repo for the Mac and `couch-gaming` (Nobara Linux). Same zsh + Powerlevel10k look on both.

```bash
git clone https://github.com/varadrane7/dotfiles ~/coding/dotfiles && ~/coding/dotfiles/install.sh
```

`install.sh` symlinks everything into `$HOME` (backing up whatever it replaces to `~/.dotfiles-backup/`), then installs:

- **Mac**: Ghostty, Hammerspoon, MesloLGS Nerd Font, tmux, gh (via `Brewfile`), oh-my-zsh + p10k.
- **Linux**: zsh, tmux, gh, Claude Code, oh-my-zsh + p10k; switches the shell to zsh, and starts the workspace tmux sessions at boot.

## Workspace on couch-gaming

Day-to-day how-to: [docs/workspace.md](docs/workspace.md), or run `ws help` on either machine.

```
~/coding/
  personal/                 account: personal  (homeassistant, njt-history, …)
  Acme/                     account: work
    CLAUDE.md               org-wide instructions for Claude
    .org/                   org.env, gitconfig, settings.json, plugin/ (skills, agents, MCP)
    api/ …
~/.claude  ~/.claude-work          Claude logins, history, memory (personal = default)
~/.config/gh  ~/.config/gh-work    GitHub logins (personal = default)
```

An account can serve several orgs; an org uses exactly one account. Git identity and `git push`
credentials follow the folder you're in.

| Command | Does |
|---|---|
| `ws login <account>` | Sign in to Claude and GitHub for an account |
| `ws new-org <Org> <account>` | Create an org folder bound to an account |
| `ws clone <Org> owner/repo…` | Clone with that org's GitHub account |
| `ws adopt <path>… [--org Org]` | Link existing repos in (default `personal`), never moves them |
| `ws ls` | Orgs, accounts, repos |
| `cw <Org> <task> [repo] [args]` | New Code Mode Claude window in that org's tmux session; each task gets its own git worktree unless `WORKTREE=no` in `org.env` or `--no-worktree` |

## From the Mac

| | |
|---|---|
| `couch` / `couch Acme` | Attach to the workspace (detach: `Ctrl-b d`; switch org: `Ctrl-b s`) |
| `fwd 3000 8123` / `unfwd 3000` | Forward ports from couch-gaming to `localhost` |
| Copy in tmux / Claude | Lands on the Mac clipboard (OSC 52 through Ghostty) |
| `Ctrl+Shift+V` | Upload the clipboard image or copied file to couch-gaming and type its path |
