# dotfiles-public

My public dotfiles: a from-scratch **Neovim** configuration, a
**Homebrew** `Brewfile` with the CLIs and apps I rely on, and a small
stow-based install script.

This is the public half of my setup — tmux, shell, and other tool configs
live in a private repo.

## Installation

Requires macOS (Homebrew) and [GNU Stow](https://www.gnu.org/software/stow/):

```sh
brew install stow
git clone https://github.com/BLaurent/dotfiles-public.git
cd dotfiles-public
./install.sh
```

`install.sh` does three things:

1. `stow --dotfiles .` — symlinks `nvim/` into `~/.config/nvim` (target set
   in [.stowrc](.stowrc)).
2. Clones [TPM](https://github.com/tmux-plugins/tpm) into
   `~/.config/tmux/plugins/tpm` (for the tmux config that ships in the
   private repo).
3. Runs [gen-italics-terminfo.sh](gen-italics-terminfo.sh) to add italics
   support to the `tmux`, `screen-256color`, and `xterm-256color` terminfo
   entries — the classic patch from tmux's FAQ. On macOS it uses
   Homebrew's `ncurses`.

To install everything in the Brewfile as well:

```sh
brew bundle
```

## Repository layout

| Path | Description |
| --- | --- |
| [`nvim/`](nvim/) | Neovim configuration (details below) |
| [`Brewfile`](Brewfile) | Homebrew taps, formulae, casks, and Go tools |
| [`install.sh`](install.sh) | Stow deployment, TPM clone, terminfo setup |
| [`gen-italics-terminfo.sh`](gen-italics-terminfo.sh) | Enables italics in tmux/terminal terminfo entries |
| [`.stowrc`](.stowrc) | Stow options — target is `~/.config` |
| [`AGENTS.md`](AGENTS.md) | Guidelines for AI coding agents working in this repo |

## Neovim

A from-scratch Lua config: `init.lua` loads `lua/config` (core options,
keymaps, diagnostics, treesitter, theming) and `lua/plugins` (plugins,
grouped by purpose).

- **Native package system** — no plugin-manager plugin; `vim.loader.enable()`
  for lazy loading, a hand-rolled `:Pack` UI on top of `vim.pack`, and a
  committed lock file (`nvim-pack-lock.json`)
- **Catppuccin Mocha** with a transparent background
- **Space** as the leader key
- mise shims and pnpm bin on `PATH`
- LSP servers and formatters install on demand via [Mason](https://github.com/mason-org/mason.nvim)

On first launch, Neovim prints the startup time and the number of active
plugins.

### Completion & LSP

[blink.cmp](https://github.com/saghen/blink.cmp) for completion
(friendly-snippets, dictionary and ripgrep sources, Copilot integration),
with per-server configurations in
[`nvim/lsp/`](nvim/lsp/):

| Language | Server(s) |
| --- | --- |
| Bash | bashls |
| C/C++ | clangd |
| Docker | dockerls |
| Go | gopls, fallow |
| Helm | helm-ls |
| JSON | jsonls (+ [SchemaStore](https://github.com/b0o/SchemaStore.nvim)) |
| Lua | lua_ls |
| Markdown | marksman |
| Python | pyright, ruff |
| Rust | [rustaceanvim](https://github.com/mrcjkb/rustaceanvim) |
| TOML | taplo |
| TypeScript / JavaScript | vtsls |
| YAML | yamlls |

### Testing & debugging

- [neotest](https://github.com/nvim-neotest/neotest) with Go and Python
  adapters, [overseer](https://github.com/stevearc/overseer.nvim) as task
  runner
- [nvim-dap](https://github.com/mfussenegger/nvim-dap) with the DAP UI,
  Docker and VS Code JS debuggers, and Go via Delve

### Editor & git

- [snacks](https://github.com/folke/snacks.nvim), lualine, noice, trouble,
  helpview, grug-far, spellwarn, todo-comments, dial, sort-keys,
  render-markdown, obsidian.nvim
- gitsigns + diffview for Git
- Treesitter with text objects, conform.nvim for formatting

### AI

- GitHub Copilot (copilot.lua + copilot-lsp + blink-copilot)
- [agentic.nvim](https://github.com/carlos-algms/agentic.nvim) and omp.nvim

## Homebrew

The [`Brewfile`](Brewfile) contains 30 taps, 227 formulae, 37 casks, and
14 Go tools. Highlights:

| Area | Tools |
| --- | --- |
| Kubernetes | k9s, helm, argocd, fluxcd, kind, k3d, kustomize, tilt, vcluster, linkerd, istioctl, kn, talosctl, trivy, cosign, mirrord, pixie, hubble, and the carvel suite (ytt, kapp, vendir, …) |
| Containers / OCI | buildkit, dagger, dive, crane, oras, skopeo, regclient, mintoolkit, nfpm, ko |
| Git | lazygit, tig, jj, git-delta, git-cliff, glab, gitlab-ci-local |
| AI / ML | ollama, gemini-cli, crush, opencode, mods, gemini, netron |
| Terminal | tmux, atuin, starship, oh-my-posh, zoxide, eza, fd, fzf, ripgrep, bat, lnav, yazi, btop, nvtop |
| Apps (casks) | alacritty, ghostty, iterm2, obsidian, drawio, rectangle, via, Nerd Fonts |

## Notes

- Stow's target is `~/.config`; `.stowrc` ignores a few paths that only
  exist in the full (private) setup.
- `gen-italics-terminfo.sh` pins Homebrew's `ncurses` Cellar path on
  Apple Silicon — if you get a "not found" error, adjust the path for
  your installed version.
