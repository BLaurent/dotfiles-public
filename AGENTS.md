# Agent Guidelines for dotfiles Repository

## Repository Overview

Personal dotfiles repository for managing development environment configurations
across multiple tools and languages. Uses GNU Stow for symlink management to
deploy configurations from this repo to home directory.

## Build, Lint, and Test Commands

### Lua/Neovim Configuration (nvim/)

**Formatting:**

```bash
stylua nvim/                     # Format Lua files (2 spaces, 120 char lines)
```

### TOML Files

**Formatting:**

```bash
taplo fmt                        # Format all TOML files with schema validation
```

### Deployment

**Install configurations:**

```bash
./install.sh                     # Deploy all configs via stow to ~/
stow <tool-name> --dotfiles -t ~/ # Deploy specific tool config
```

## Code Style Guidelines

### Python

**Formatting & Line Length:**

- **Formatter:** Black (88 characters per line)
- **Target version:** Python 3.11+
- **Line length:** 88 characters (enforced by Black)

**Linting:**

- **Tool:** Ruff (replaces flake8, isort, pyupgrade)
- **Rules enabled:** pycodestyle (E/W), Pyflakes (F), isort (I), flake8-bugbear
  (B), flake8-comprehensions (C4), pyupgrade (UP), flake8-unused-arguments
  (ARG), flake8-simplify (SIM)
- **Ignored:** E501 (line length - handled by Black), B008 (function calls in
  defaults), B904 (raise without from)

**Type Hints:**

- **Required:** All function definitions must have type hints (mypy strict mode)
- **Configuration:** Disallow untyped defs, incomplete defs, untyped decorators
- **Tool:** mypy with strict settings

**Imports:**

- **Order:** Standard library → Third-party → First-party (src)
- **First-party imports:** `from src.models import Album`
- **Known first-party:** `["src"]` configured in isort
- **Style:** Absolute imports preferred

**Naming Conventions:**

- **Functions/Variables:** `snake_case`
- **Classes:** `PascalCase`
- **Constants:** `UPPER_SNAKE_CASE`
- **Private members:** `_leading_underscore`

**Error Handling:**

- Explicit exception types (avoid bare `except:`)
- Use `raise ... from e` to chain exceptions when re-raising
- Type hint exceptions in docstrings or function signatures

**Testing:**

- **Framework:** pytest with markers (unit, integration, contract, slow)
- **Coverage:** Minimum 70% required
- **Test location:** `tests/` directory with subdirectories by type
- **Test naming:** `test_*.py` files, `test_*` functions, `Test*` classes
- **Fixtures:** Use pytest fixtures, allow unused arguments in test files

### Lua (Neovim Configuration)

**Formatting:**

- **Tool:** stylua
- **Indentation:** 2 spaces
- **Line width:** 120 characters

**Imports:**

- Use `require("module.name")` for module imports
- Local modules: `require("config.options")`

**Error Handling:**

- Use `pcall()` for functions that may fail
- Check return values from pcall: `local ok, result = pcall(func)`

**Naming Conventions:**

- Follow Neovim/Lua community conventions
- Variables: `snake_case`
- Private functions: `local function _private_func()`

### Shell Scripts

**Style:**

- Use `#!/usr/bin/env bash` or `#!/usr/bin/env sh` shebang
- Quote variables: `"$var"` not `$var`
- Use `set -e` for error handling (exit on error)
- Use `set -u` for undefined variable detection
- Prefer `[[` over `[` for conditionals in bash

**Naming:**

- Scripts: `kebab-case.sh`
- Functions: `snake_case`
- Variables: `UPPER_CASE` for globals, `lower_case` for locals

### Configuration Files

**TOML:**

- Use for modern tools (mise, starship, alacritty, pyproject.toml)
- Format with taplo for consistency
- Use schema validation when available

**YAML:**

- Use for GitHub CLI, lazygit, Kubernetes tools
- 2-space indentation
- Quote strings when needed for special characters

**JSON:**

- Use for OpenCode, package.json, lock files
- Pretty-print with 2-space indentation

## Project Structure

```
dotfiles/
├── {tool}/              # One directory per tool/application
│   └── config files     # Tool-specific configurations
├── opencode/            # AI agent configurations
│   ├── agent/           # Custom agent instruction files
│   ├── skill/           # Reusable agent skills
│   └── config.json      # OpenCode configuration
├── nvim/                # Neovim configuration
│   └── lua/config/      # Lua configuration modules
├── install.sh           # Stow-based deployment script
└── Brewfile             # Homebrew dependencies
```

## Key Tools & Technologies

**Version Management:**

- `mise` - Polyglot runtime manager (replaces asdf)
- `uv` - Fast Python package manager (preferred over pip/poetry)

**Development Tools:**

- Neovim (nightly via mise)
- Docker/Kubernetes ecosystem
- tmux (terminal multiplexer)
- lazygit (git TUI)

**Languages:**

- Python 3.13, Java 21, Go, Rust, Node 24.7, Lua 5.1

## Agent-Specific Notes

**OpenCode Configuration:**

- Custom agents available in `opencode/agent/`
- Skills available: changelog-generator, subagent-driven-development,
  test-driven-development, using-git-worktrees
- Formatters configured: markdown (deno), YAML (yamlfmt), C++ (clang-format)
- Prettier disabled in favor of language-specific formatters
- Be extremely concise. Sacrifice grammar for the sake of conciseness.

**Git Workflow:**

- Use conventional commits (see `opencode/agent/conventional-committer.md`)
- Git worktrees available for feature isolation

**When Making Changes:**

1. Read existing code/config to understand patterns
2. Follow existing conventions in each tool's directory
3. For Python projects: ensure tests pass and coverage meets 70%+
4. For configs: validate with appropriate tool (taplo, yamlfmt, etc.)
5. Test deployment with stow before committing

**Quality Gates:**

- Python: All of ruff, black, mypy, and pytest must pass
- Lua: stylua formatting must be applied
- TOML: taplo formatting must be applied
