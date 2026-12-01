# ninegene/.github

Shared AI-agent context and the **starting point for developer setup** for the repos under the [ninegene](https://github.com/ninegene) GitHub account.

> **This repo is public.** Don't commit personal information or secrets here.

- [AGENTS-base.md](AGENTS-base.md): context for AI coding agents about the local workspace; [AGENTS.md](AGENTS.md) covers this repo
- [repo-settings/](repo-settings/README.md): JSON defaults and a check/apply helper for new repos: GitHub Free-compatible settings, `main`, and squash-only PR merges
- `.agent/skills/`: workspace-specific skills (none at present). Shared skills such as [GitHub Wiki maintenance](https://github.com/winmetta/agent-skills/tree/main/skills/github-wiki) come from the [winmetta/agent-skills](https://github.com/winmetta/agent-skills) catalog
- [link-workspace.sh](link-workspace.sh): sets up the local workspace (symlinks into the workspace root)
- [bootstrap-dev-env.sh](bootstrap-dev-env.sh): installs the shared developer tools (macOS only for now)
- [.vscode-base/](.vscode-base/): shared VS Code workspace settings, tasks and extensions
- [.editorconfig](.editorconfig): shared indentation, line-ending and column settings for Markdown and shell scripts
- [.markdownlint.json](.markdownlint.json): shared markdownlint rules (long lines allowed)
- [.vscode-base/extensions.json](.vscode-base/extensions.json): VS Code extensions, all installed by `bootstrap-dev-env.sh`

## Languages

The languages I work with most often are **Bash**, **JavaScript/TypeScript** and **Python**. **Go** and **Elixir/Erlang** come up on some projects. I also use **Java, Kotlin and Groovy**, but mostly at work, not in personal projects, so nothing here is set up for them.

I also have experience with **Terraform** for provisioning cloud resources on **AWS, Azure and Google Cloud**, for both work and personal projects.

The shared editor settings configure formatting, linting and type checking for each language:

| Language                 | Format                                             | Lint / type check                           |
| ------------------------ | -------------------------------------------------- | ------------------------------------------- |
| Bash                     | shfmt                                              | ShellCheck                                  |
| JavaScript / TypeScript  | Prettier (only where a repo has a Prettier config) | ESLint, TypeScript                          |
| Python (managed with uv) | Ruff                                               | Ruff, Pyright                               |
| Go                       | gofmt (golang.go)                                  | gopls with staticcheck                      |
| Elixir / Erlang          | `mix format` (ElixirLS)                            | ElixirLS with Dialyzer, erlang-ls           |
| Terraform                | `terraform fmt` (HashiCorp Terraform extension)    | Terraform language server, validate on save |

## Developer setup

Do these steps once, in order.

### 1. Install tools

**Required:** [Git](https://git-scm.com/downloads), [GitHub CLI (`gh`)](https://cli.github.com/)
**Recommended:** [Visual Studio Code](https://code.visualstudio.com/download), [Claude desktop app](https://claude.com/download)

### 2. Set up the workspace

All repos are cloned side by side under one **workspace root**, recommended `~/ninegene`. The root itself is not a git repo. It holds this `.github` clone and the other repo clones.

```bash
WORKSPACE=~/ninegene
mkdir -p "$WORKSPACE" && cd "$WORKSPACE"
gh auth login          # if not already logged in
gh repo clone ninegene/.github
./.github/link-workspace.sh
```

`link-workspace.sh` creates these symlinks in the workspace root and is safe to run more than once:

```
<workspace>/
├── .github/                          # this repo
├── .editorconfig -> .github/.editorconfig
├── .markdownlint.json -> .github/.markdownlint.json
├── .vscode -> .github/.vscode-base
├── AGENTS.md -> .github/AGENTS-base.md
└── <repo-name>/                      # other repos, cloned as needed
```

Workspace-specific skills (none at present) are maintained once in `.github/.agent/skills/<name>/`. The script creates a per-skill link in the workspace's `.agent/skills/`, plus the discovery locations used by [Codex](https://developers.openai.com/codex/skills), [GitHub Copilot](https://docs.github.com/en/copilot/reference/customization-cheat-sheet) (`.agents/skills/`), and [Claude](https://code.claude.com/docs/en/skills) (`.claude/skills/`). Re-run it after adding one. Existing conflicting paths are skipped and reported instead of overwritten.

#### Open the workspace in VS Code

Open the workspace root as a folder to see all cloned repositories:

```bash
code "$WORKSPACE"
```

VS Code uses the root's `.vscode` settings in this view; settings in nested repositories may not apply. Open an individual repository as a folder to use its own settings. Existing machines can rerun `link-workspace.sh` to migrate the old links. The script leaves conflicting user-owned paths alone and reports them.

### 3. Clone the repos you need

Always clone from the workspace root:

```bash
cd "$WORKSPACE"
gh repo list ninegene --limit 100          # see what exists
gh repo clone ninegene/<repo-name>         # clone one repo
```

### 4. Install the shared dev tools

Run once per machine, from the workspace root:

```bash
./.github/bootstrap-dev-env.sh
```

Safe to re-run. On **macOS** it installs Xcode Command Line Tools, Homebrew, `git`, `curl`, `gh`, `shellcheck`, `shfmt`, [uv](https://docs.astral.sh/uv/) (Python versions, virtualenvs and dependencies), Go, Elixir (with Erlang), Terraform (from the `hashicorp/tap` tap, since Homebrew core no longer ships it), AWS CLI, Azure CLI, Google Cloud CLI, VS Code, Claude Code, Codex CLI, [Antigravity CLI](https://antigravity.google/docs/cli/) (`brew install --cask antigravity-cli`), **every extension listed in [.vscode-base/extensions.json](.vscode-base/extensions.json)** and [nvm](https://github.com/nvm-sh/nvm). To add or drop an extension, edit that file. Tools already on `PATH` are skipped. If a tool fails, the script keeps going and lists failures with a manual fix at the end. Other operating systems are not supported yet. After it finishes, sign in with `gh auth login`, `claude`, `codex`, `agy`, `aws configure sso`, `az login` and `gcloud auth login`.

It does **not** set up any individual repo. Each repo documents its own setup in its `README.md` / `AGENTS.md`.

### 5. Install the review skills and the reviewer App

PRs are reviewed locally with the shared skills `local-change-review` and `local-pr-review` from [winmetta/agent-skills](https://github.com/winmetta/agent-skills) (Node 20+; needs `claude` or `codex`):

```bash
npx skills@latest add winmetta/agent-skills --skill local-change-review --skill local-pr-review --skill pr-description -a claude-code -a codex -g
```

Posting reviews also needs the `ninegene-reviewer` GitHub App's private key at `~/.config/local-pr-review/app-ninegene.pem` (mode 600; never commit it). The App, its public App ID and how to choose between it and other owners' Apps are in [AGENTS-base.md §6](AGENTS-base.md#6-pull-request-review). Follow the skill's `references/github-app-setup.md` to create an App or key.

## Editing AGENTS.md

Edit `.github/AGENTS-base.md` (the workspace-root `AGENTS.md` is a symlink to it), then commit and push from inside `.github/`. Other machines get the update with `git -C .github pull`.
