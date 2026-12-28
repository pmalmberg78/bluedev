# Dotfiles Setup: Git + Stow

A simple, robust approach is **a git repository containing your dotfiles + GNU Stow for installing symlinks**, while keeping credentials and machine-specific files outside the repository.

## Suggested layout

Each top-level directory is a Stow “package,” and its contents mirror your home directory:

```text
dotfiles/
├── zsh/
│   ├── .zshrc
│   └── .zsh/...
├── niri/
│   └── .config/niri/
│       └── config.kdl
├── opencode/
│   └── .config/opencode/
│       └── opencode.json
└── ssh/
    └── .ssh/
        └── config
```

Then bootstrap a new machine with:

```bash
git clone <your-repo-url> ~/.dotfiles
cd ~/.dotfiles

# Keep ~/.ssh as a real directory so Stow links config rather than
# potentially linking the whole directory.
mkdir -p ~/.ssh

stow -t "$HOME" zsh niri opencode ssh

chmod 700 ~/.ssh
chmod 600 ~/.ssh/config
```

Replace `<your-repo-url>` with your repository URL. If files such as `~/.zshrc` already exist, back them up or rename them first; Stow will not silently overwrite conflicts. To remove the links later:

```bash
stow -D -t "$HOME" zsh niri opencode ssh
```

Because Stow uses symlinks, edits to installed configs directly modify the git working tree—remember to commit them.

## What should go in git

| Area | Version in git | Keep local/outside git |
|---|---|---|
| Zsh | `.zshrc`, functions, aliases, plugin configuration | History, sessions, caches, local plugin installations |
| Niri | `config.kdl`, tracked scripts | Machine-specific wallpapers, state, local monitor overrides if desired |
| OpenCode | Global configuration such as `opencode.json` | Auth/token files, session data, logs, local state |
| SSH | A sanitized `~/.ssh/config` | Private keys, local overrides, credentials |

Project-specific OpenCode settings should generally stay in each project’s repository rather than in your global dotfiles.

## SSH: the important security rule

**Never commit private keys or authentication tokens.** This includes files such as:

```text
~/.ssh/id_ed25519
~/.ssh/id_rsa
```

Also avoid committing other providers’ auth files merely because they happen to be configuration.

For SSH:

- Keep `~/.ssh/config` in git if it contains no sensitive information.
- If it reveals internal hostnames, usernames, jump hosts, or infrastructure details, use a **private repository** or track a sanitized public version.
- Keep machine-specific settings in an ignored file such as `~/.ssh/config.local`, and reference it with an `Include` directive.
- Keep private keys as ordinary local files, with permissions `600`; do not symlink them into the dotfiles repo.
- Use `ssh-agent` or a hardware security key where practical.
- If you need keys on another machine, generate a new key or retrieve one through a password manager/encrypted secret store—not through git.

Adding `.gitignore` rules is useful defense in depth, but **`.gitignore` should not be your only protection against accidentally committing secrets**.

If you later need per-machine templating, conditional configuration, or encrypted secret handling, **chezmoi** is a good alternative to Stow. For your current use case, however, **git + Stow + local SSH keys** is straightforward and sufficient.
