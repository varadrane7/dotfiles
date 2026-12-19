# Working in the couch-gaming workspace

Claude Code runs on couch-gaming inside tmux. The Mac only shows it, so closing
Ghostty or sleeping the Mac stops nothing. Show this guide any time: `ws help`.

## Every day

1. In Ghostty on the Mac, run `couch <Org>` (or `couch` for personal).
2. Start a task: `cw <Org> <task> <repo>`, for example `cw Acme fix-login api`.
   Claude opens in a new window with Code Mode and auto mode on.
3. Leave with `Ctrl-b d`, or close Ghostty. The work continues.
4. Come back with `couch <Org>`.

## Personal projects

`personal` is an org like any other, so the same commands work. Its repos live in
`~/coding/personal/<repo>` and use your own Claude and GitHub logins.

1. On the Mac, run `couch` (no name needed).
2. Start Claude in a repo: `cw personal <task> <repo>`, for example
   `cw personal lights homeassistant`.
3. Resume that repo's last conversation: `cw personal lights homeassistant --continue`

| Want | Run on couch-gaming |
|---|---|
| Work without Claude | `cd ~/coding/personal/<repo>` in a shell window |
| Add a repo from GitHub | `ws clone personal owner/repo` |
| Start a new project | `mkdir ~/coding/personal/<name>`, then `cw personal <task> <name>` |
| Restart a repo's containers | `docker compose restart` in its folder |
| See its logs | `docker compose logs -f --tail 50` in its folder |

Personal tasks edit the repo folder itself, not a worktree, because some of those
folders run live services. Two tasks in one repo therefore change the same files.

If you move a folder that has containers, run `docker compose stop` first, then
`docker compose up -d` in the new place. Add `--force-recreate` if a container
cannot find a file at the old path.

## Keys (press Ctrl-b, let go, then the key)

| Keys | Does |
|---|---|
| `Ctrl-b w` | Pick a window (task) |
| `Ctrl-b 1`, `2`, … | Jump to that window |
| `Ctrl-b s` | Switch org |
| `Ctrl-b c` | New shell window |
| `Ctrl-b d` | Detach; everything keeps running |
| `Ctrl-b X` (capital X) | Close this window and whatever runs in it, without asking |

To end a task, type `/exit` in Claude and the window closes. "Pane is dead" means
Claude stopped with an error; read it, then press `Ctrl-b X`. To close a shell
window, type `exit`. If you close an org's last window, its session ends;
`couch` creates it again.

## Worktrees

- In orgs with `WORKTREE=yes` in `<Org>/.org/org.env`, each task works in its own
  copy of the repo: `<repo>/.claude/worktrees/<task>`. The main checkout is untouched.
- The same task name opens the same worktree again.
- Resume its conversation, for example after a reboot: `cw <Org> <task> <repo> --continue`
- Work in the main checkout instead: add `--no-worktree`.
- Files ignored by git, such as `.env`, are not copied. List them in a
  `.worktreeinclude` file in the repo to copy them.
- `personal` has worktrees off, because some of those folders run live services.
  Add `--worktree <name>` when you want one.

## Copy, paste, ports

| Want | Do |
|---|---|
| Copy text from couch-gaming | Select it with the mouse, then `Cmd+V` on the Mac |
| Paste a screenshot or a file copied in Finder | `Ctrl+Shift+V` in Ghostty |
| Open a dev server on the Mac | `fwd 3000` in a Mac tab, then `localhost:3000`; stop with `unfwd 3000` |
| Accept the grey suggestion | Right arrow; `Option+F` takes one word |
| Drop-down terminal | `` Ctrl+` `` |

`Ctrl+Shift+V` needs Hammerspoon, and `` Ctrl+` `` needs Ghostty, turned on in
System Settings > Privacy & Security > Accessibility.

## Orgs, accounts, repos

| Want | Run on couch-gaming |
|---|---|
| See orgs, accounts and repos | `ws ls` |
| Add a repo | `ws clone <Org> owner/repo` |
| Add an org | `ws login <account>`, then `ws new-org <Org> <account>` |
| Add an existing folder without moving it | `ws adopt <path> --org <Org>` |

The first worktree task in each repo asks whether you trust the repo. Accept, then
type `/exit`, and the worktree session opens by itself. This happens once per repo.

Org-wide notes for Claude go in `<Org>/CLAUDE.md`. Org skills and agents go in
`<Org>/.org/plugin/`, and org settings in `<Org>/.org/settings.json`.
