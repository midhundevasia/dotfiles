# dotfiles

A small, simple template for keeping your Mac's config files in one git repo.

Every config file lives in `~/.dotfiles/home/`, and the path your tools expect (like `~/.zshrc`) is a **symlink** pointing into this repo. Edit a file, and the change is tracked. Get a new Mac, and you're one clone away from your setup.

The full walkthrough is in the blog post: [How my dotfiles repo works (and how to build your own)](https://midhundev.asia/blog/2026/how-my-dotfiles-repo-works).

![A terminal session: installing the dotfiles, checking the links, searching aliases with cheat, and adding a new file](docs/images/demo.gif)

![The repo layout](docs/images/01-repo-tree.png)

## How it works

- **`home/` mirrors your home folder.** `home/.zshrc` is linked to `~/.zshrc`, and `home/.config/git/ignore` is linked to `~/.config/git/ignore`. The path inside `home/` is where the file goes.
- **`install.sh` creates the links.** If a file is already there, it's moved aside as `<name>.pre-dotfiles` first, so nothing is lost. It's safe to run again; files that are already linked are skipped.
- **`install.sh --check` finds broken links.** Some apps save by writing a new file over the link, and your changes silently stop reaching the repo. `--check` (or the `dotcheck` alias) lists them, and running `./install.sh` again repairs them.
- **`Brewfile` lists your apps and tools.** `brew bundle` installs everything on it.
- **`.zshrc` stays thin; `.bash_profile` holds your shortcuts.** Both bash and zsh load `.bash_profile`, so your aliases work in either shell.

![install.sh linking files and backing up an existing .zshrc](docs/images/02-install.png)

## Quick start

1. Click **Use this template** on GitHub to make your own copy. Make it **private** if you'll add anything personal.
2. Clone it:
   ```bash
   git clone git@github.com:<you>/dotfiles.git ~/.dotfiles
   ```
3. Put your name and email in `home/.gitconfig`.
4. **Keep what you already have.** `install.sh` moves any existing `~/.zshrc`, `~/.bash_profile` and `~/.gitconfig` aside, as `*.pre-dotfiles`. Copy anything you want to keep from your current files into the ones in `home/` first.
5. Install your tools, then link everything:
   ```bash
   cd ~/.dotfiles
   brew bundle --file=Brewfile
   ./install.sh
   ```
6. Open a new terminal.

Oh My Zsh is optional. `.zshrc` loads it if it's installed. If you install it, use `--keep-zshrc` so it doesn't replace your file. The command is at the top of `home/.zshrc`.

## Adding your own file

Move the file into `home/` at the same path it has under `~`, then run `install.sh`:

```bash
mv ~/.vimrc ~/.dotfiles/home/.vimrc
~/.dotfiles/install.sh        # links ~/.vimrc -> ~/.dotfiles/home/.vimrc
```

![Moving .vimrc into the repo and linking it](docs/images/07-add-file.png)

Files in subfolders work the same way. For example, VS Code's settings go in `home/Library/Application Support/Code/User/settings.json`.

**Always edit the copy in `~/.dotfiles/home/`**, not the link. They're the same file, but some editors replace a link when they save.

## Adding your own aliases

Add them at the end of `home/.bash_profile`, under `My aliases`, with a `# comment`:

```bash
alias serve='python3 -m http.server'   # share this folder on :8000
```

Run `reload`, and the alias is ready. It also shows up in the cheat sheet.

## The cheat sheet

Type `cheat`, or press **Option+/** anywhere on the prompt, to search every alias and function. The list is built from the section headers and `# comments` in `.bash_profile`, so anything you add shows up automatically. Press Enter to put the command on your prompt.

![The cheat picker listing aliases with their section and comment](docs/images/05-cheat.png)

The picker needs `fzf`, which is in the Brewfile. In iTerm2, set **Profiles → Keys → Left Option key** to **Esc+** so Option+/ works.

## Everyday commands

| Command | What it does |
| --- | --- |
| `dot` | `cd` into this repo |
| `dotcheck` | List links an app has replaced with a real file |
| `dotsave "message"` | Update the Brewfile, then commit and push |
| `reload` | Restart the shell after editing your dotfiles |
| `cheat [query]` | Search your aliases and functions |

![dotcheck finding a replaced link, install.sh repairing it](docs/images/04-dotcheck.png)

## What's included

| File | Purpose |
| --- | --- |
| `install.sh` | Links `home/` into `~`, backs up what's there, `--check` mode |
| `Brewfile` | Tools and apps to install with `brew bundle` |
| `home/.zshrc` | zsh-only settings; optional Oh My Zsh; loads `.bash_profile` |
| `home/.bash_profile` | Sample aliases and functions, `dotsave`, the cheat sheet |
| `home/.gitconfig` | Sensible git defaults; your name and email go here |
| `home/.config/git/ignore` | Global gitignore for every repo (macOS, editors, secrets, build output) |
| `home/.claude/CLAUDE.md` | Starter notes for Claude Code about your machine and how you work |
| `examples/ssh-config` | An SSH config to copy into `home/.ssh/config` if you want one |

## Make it look like the screenshots

The template works without these, but your terminal will look plainer than the images here. To get closer:

1. **Prompt:** install [Oh My Zsh](https://ohmyz.sh). `.zshrc` finds it and uses the `robbyrussell` theme. `--keep-zshrc` stops the installer replacing your file:
   ```bash
   sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended --keep-zshrc
   ```
2. **Font:** run `brew install --cask font-jetbrains-mono`, then choose it in iTerm2 under **Settings → Profiles → Text**.
3. **Colours:** pick any dark preset in iTerm2 under **Settings → Profiles → Colors**.
4. **Option+/ shortcut:** set **Settings → Profiles → Keys → Left Option key** to **Esc+**.

## Optional tools

None of these are in the `Brewfile`, so you only get what you choose. Install the ones you want, then run `dotsave "Add tools"` to record them in your `Brewfile` for your next Mac.

### APIs & networking

```bash
brew install httpie mkcert
```

| Tool | What it's for |
| --- | --- |
| [httpie](https://httpie.io) | Test APIs with a friendlier `curl`: `http POST :8080/users name=sam` |
| [mkcert](https://github.com/FiloSottile/mkcert) | Trusted HTTPS certificates for `localhost`. Run `mkcert -install` once; it asks for your password |

### Everyday dev tools

```bash
brew install lazygit git-delta direnv zoxide fd yq
```

| Tool | What it's for | Setup |
| --- | --- | --- |
| [lazygit](https://github.com/jesseduffield/lazygit) | Stage, commit and rebase in a terminal UI | None |
| [delta](https://github.com/dandavison/delta) | Readable, coloured `git diff` | `git config --global core.pager delta` |
| [direnv](https://direnv.net) | Load a project's settings when you `cd` into it | Add `eval "$(direnv hook zsh)"` to `home/.zshrc` |
| [zoxide](https://github.com/ajeetdsouza/zoxide) | Jump to folders you use often: `z proj` | Add `eval "$(zoxide init zsh)"` to `home/.zshrc` |
| [fd](https://github.com/sharkdp/fd) | Find files by name, quickly | None |
| [yq](https://github.com/mikefarah/yq) | Read and edit YAML, like `jq` does for JSON | None |

### Languages

```bash
brew install uv fnm
```

| Tool | What it's for | Setup |
| --- | --- | --- |
| [uv](https://docs.astral.sh/uv/) | Python versions, virtual environments and packages | None |
| [fnm](https://github.com/Schniz/fnm) | Switch Node versions per project | Add `eval "$(fnm env --use-on-cd --shell zsh)"` to `home/.zshrc` |

### Containers & Kubernetes

```bash
brew install kubernetes-cli helm k9s kubectx
```

| Tool | What it's for |
| --- | --- |
| [kubectl](https://kubernetes.io/docs/reference/kubectl/) | The main Kubernetes command |
| [helm](https://helm.sh) | Install packaged apps into a cluster |
| [k9s](https://k9scli.io) | Browse pods and logs in a terminal UI |
| [kubectx](https://github.com/ahmetb/kubectx) | Switch cluster (`kubectx`) and namespace (`kubens`) |

You'll also need a cluster to connect to. [OrbStack](https://orbstack.dev) runs Docker and a local Kubernetes cluster on a Mac; check its licence terms if you use it for work.

## What not to put in here

- **Secrets:** private keys, tokens and passwords. `~/.ssh/config` is fine, but the keys it points to are not.
- **Files an app rewrites constantly.** The link keeps breaking. Look for a profile or import file the app reads instead.

## Setting up a new Mac

1. Install [Homebrew](https://brew.sh).
2. `git clone git@github.com:<you>/dotfiles.git ~/.dotfiles`
3. `brew bundle --file=~/.dotfiles/Brewfile`
4. `~/.dotfiles/install.sh`

## License

[MIT](LICENSE)
