# AGENTS.md: ninegene Personal Workspace

The **workspace root** (the directory containing this file, usually `~/ninegene/` but it may be anywhere) is **not a git repository**. It is a local workspace that holds clones of repositories from the [`ninegene` GitHub user account](https://github.com/ninegene). Each subdirectory is its own independent git repo with its own history, tooling, and conventions.

The workspace-root `AGENTS.md` is a symlink to `.github/AGENTS-base.md` in the [ninegene/.github](https://github.com/ninegene/.github) repo. Developer setup instructions are in `.github/README.md`.

**Before working inside a repo, read that repo's own `AGENTS.md` / `README.md`.** Repo-level instructions override this file. This file only covers conventions shared by every repo.

## 1. This repo is public

`ninegene/.github` is a **public** repository. Everything committed here, including this file, is visible to the world.

- **Never add personal information** (real names of other people, addresses, phone numbers, emails, cloud account IDs, machine names, private repo names or details). The public GitHub App ID in §6 is the one identifier allowed here: it is not a secret.
- **Never add secrets** (passwords, API keys, tokens, SSH keys, GitHub App private keys, `.env` contents).
- Keep content generic: conventions, tooling, and setup steps only.

## 2. About this workspace

`ninegene` holds personal projects. Some are public, some are private, and some are forks or third-party clones kept for reference. Each repo's own docs say what it is.

### The winmetta organization

The owner of this account is also a maintainer of the public [`winmetta`](https://github.com/winmetta) GitHub organization (a nonprofit). Org repos belong to a separate workspace with its own [`.github/AGENTS.md`](https://github.com/winmetta/.github/blob/main/AGENTS.md), and that file governs them. This file governs the `ninegene` account only. Several rules below come from the org's workspace file and the shared [winmetta/agent-skills](https://github.com/winmetta/agent-skills) catalog; keep them aligned when either changes, but never copy org-private details here (§1). When a task involves both, work in each workspace under its own file, and use the GitHub App for each repo's owner (§6).

### Shared GitHub Wiki

The [shared wiki](https://github.com/ninegene/.github/wiki) belongs to [ninegene/.github](https://github.com/ninegene/.github), but its Git history is separate. Clone it from the workspace root with `gh repo clone ninegene/.github.wiki` and edit pages in `.github.wiki/`, not inside `.github/`. Its default branch is `master`; pages can also be edited in the browser, so check for remote changes before editing or publishing.

Use the `github-wiki` skill from the shared catalog (see "Shared agent skills" in §5) for page format, navigation, and URLs. Wiki content is public: apply §1. Preparing wiki edits does not authorize a commit or publication; follow §5.

### The personal site: ninegene.com

[`ninegene/ninegene.com`](https://github.com/ninegene/ninegene.com) is the public personal site at https://ninegene.com: projects, learning resources and the owner's background, so people can find the work without social networks. Each project it shows is one Markdown file in its `src/content/projects/`, with a status (`available`, `in development`, `planned` or `historical`). Its own `AGENTS.md` has the content, privacy and design rules; read it before adding or changing an entry. When a project's status, live URL or visibility changes, its entry on the site may need the same change.

Workspace-specific skills (none at present) work with Claude, Codex, and GitHub Copilot. The source lives in `.github/.agent/skills/<name>/`; run `.github/link-workspace.sh` to link each skill into the workspace root (usually `~/ninegene/`) at `.claude/skills/` (Claude), `.agents/skills/` (Codex, Copilot), and `.agent/skills/`. Edit the source in `.github` only, and start agent sessions from the workspace root so those links are discovered.

## 3. Discovering repositories

This file intentionally does **not** list repositories, apart from the personal site (§2), the archived ones noted below, which agents must not work on, and the local dev port registry in §4, the one list that must be kept current. Repos get created, archived, cloned, and deleted over time, so any list here would go stale. Discover the current state instead:

- **Archived repos:** `bootstrap` (an old dotfiles and machine-setup repo) is archived and read-only; its role is now covered by `winmetta/bootstrap-dev-env`. Read it for reference only. Don't open PRs against it, change its files (including a local clone), or unarchive it. Check any other repo with `isArchived` before working in it: `gh repo list` includes archived repos unless you add `--no-archived`.
- **Local clones:** each subdirectory of the workspace root that contains a `.git/` is a clone. Which repos are cloned varies by machine and over time.
- **All own repos (source of truth):**
  ```bash
  gh repo list ninegene --limit 100 --json name,description,visibility,isArchived,isFork,primaryLanguage,homepageUrl
  gh repo view ninegene/<repo-name>
  ```
- **Getting a repo that isn't cloned yet:** run `gh repo clone ninegene/<repo-name>` from the workspace root.
- **What a repo does:** read its `AGENTS.md` / `README.md`, not this file.

## 4. Conventions for repos

- **Location:** clone or create every `ninegene` repo directly under the workspace root as `<workspace>/<repo-name>/`, using the GitHub repo name as the directory name.
- **Agent docs:** every repo should have its own `AGENTS.md` (current Claude Code reads it directly, so no `CLAUDE.md` is needed). Cover what the repo is, commands, architecture, and conventions specific to that repo.
- **Task runner:** when a repo needs a task file, prefer `just` with a `justfile` for commands such as setup, lint, test and release. Use `make` / `Makefile` only when make is a better fit, such as C or C++ builds that benefit from file dependencies and incremental compilation.
- **Dev server lifecycle:** every repo with a local development server must provide a just recipe to start it and a corresponding stop recipe named by adding `-stop` to the start recipe (for example, `just dev` and `just dev-stop`, or `just web-dev` and `just web-dev-stop`). The stop recipe should target only that repo's registered local port and report when no server is running; document both commands in the repo's README and `AGENTS.md`.
- **Local ports:** every repo with a dev server or an API uses its own fixed port from the registry in "Local dev ports" below, so servers from different repos can run at the same time. A new repo takes the next unused block and adds it to the registry in the same change that creates the server. Never use a framework default (Astro's 4321, Vite's 5173, 3000, 8000, 8080, 8787) in repo config.
- **Shell utilities:** prefer GNU Coreutils (the GNU project, not uutils), sed, grep, Findutils, Gawk, Diffutils, tar, patch, gzip and wget for consistent development commands on macOS and Linux. Activate mise (or use `mise exec -- <command>`) and verify the implementation with `<command> --version` when GNU-specific behavior matters. Bootstrap code that runs before these tools are installed must work with the system utilities; keep OS-specific operations explicit and test on both platforms.
- **Visibility:** choose per repo. Anything with credentials, personal data, or private notes is **private**. Never commit secrets. Use env vars or local config files listed in `.gitignore`.
- **Default branch:** use `main` for new repositories. Initialize explicitly with `git init -b main`; do not rely on a machine's Git default. Do not rename branches in existing repositories without authorization. The separate GitHub Wiki clone's `master` branch is unaffected.
- **New-repository settings:** follow [repo-settings/README.md](repo-settings/README.md) in this repo. After an authorized initial commit/push creates remote `main`, apply [repo-settings/repository.json](repo-settings/repository.json) using `python3 .github/scripts/repository-settings.py ninegene/<repo-name> --apply` from the workspace root, then run the command without `--apply` to verify. The baseline uses GitHub Free-compatible repository settings: `main`, squash-only PR merges with PR title/body defaults, automatic head-branch deletion, and disabled auto-merge. It does not create or manage rulesets, required approvals, or branch protections. Do not report setup complete until the managed settings are verified. Preserve the user's commit/push scope; report pending bootstrap steps when not authorized. Do not bulk-apply to existing repos without authorization or alter unrelated settings.
- **Ask whether a new repo belongs on ninegene.com.** When creating a new repository under the `ninegene` account (not a fork or a third-party clone), ask the user whether it should be listed on the personal site (§2), and if so with which status, and whether to link its source (only for a public repo). Don't add it without a yes. If yes, add its entry in `ninegene.com` as a separate change in that repo, following its `AGENTS.md`.
- **Dependency updates:** use GitHub's built-in Dependabot, not a third-party app. Add `.github/dependabot.yml` with monthly version updates for each ecosystem the repo uses (npm, pip, GitHub Actions, Docker, ...), so outdated packages still get PRs even when nobody checks, in a small monthly batch rather than a weekly stream. Monthly applies to version updates only: Dependabot security updates, once enabled in the repo settings, arrive when an advisory is published, whatever the schedule. Dependabot doesn't read `mise.toml`, so for runtimes and CLIs pinned there (Node.js, Python, Pulumi, ...) add a scheduled workflow that compares them with the newest LTS or release and keeps an issue open while they are behind; `ninegene/ninegene.com` (`scripts/check-versions.mjs`, `.github/workflows/version-check.yml`) is the reference. Dependabot's PRs go through the same review and CI as any other PR; their titles come from Dependabot and don't end with the branch name, which is fine.
- **Third-party clones:** the workspace may also contain clones of repos owned by other people (e.g. cheatsheets, plugin collections). Treat them as **read-only references**: don't edit, commit, or push in them, and don't apply this file's conventions to them. Their `origin` is not under `ninegene`.

### Local dev ports

Each repo that serves something locally owns one block of ten ports in the range 4400-4499, laid out the same way everywhere:

| Offset       | Use                                                                                 |
| ------------ | ----------------------------------------------------------------------------------- |
| `+0`         | Dev server and preview (Astro serves both from `server.port`, so run one at a time) |
| `+1`         | Spare for the repo (a second service, an API next to the site)                      |
| `+2`         | Automated browser or end-to-end tests                                               |
| `+3` to `+9` | Unassigned                                                                          |

| Block     | Repo                                                                        | Dev and preview | Tests                                                           |
| --------- | --------------------------------------------------------------------------- | --------------- | --------------------------------------------------------------- |
| 4400-4409 | [ninegene/ninegene.com](https://github.com/ninegene/ninegene.com)           | 4400            | none                                                            |
| 4410-4419 | [ninegene/shell-explain](https://github.com/ninegene/shell-explain)         | 4410            | 4412 (the test script picks a free port and falls back to this) |
| 4420-4429 | [ninegene/sqlite-lab](https://github.com/ninegene/sqlite-lab)               | 4420            | none                                                            |
| 4430-4439 | [ninegene/computer-literacy](https://github.com/ninegene/computer-literacy) | 4430            | 4432                                                            |
| 4440-4499 | Unused: next free block is **4440**                                         |                 |                                                                 |

Rules:

- **New repo:** pick the next free block (4440, then 4450, and so on), set the port in the repo's config (for Astro, `server: { host: '127.0.0.1', port }` and `vite: { server: { strictPort: true } }`), mention it in the repo's README and `AGENTS.md`, and add a row to the table above in a `.github` PR. Before choosing, run `lsof -iTCP -sTCP:LISTEN -nP | grep ':44'` to see what is already listening.
- **Fail, don't drift:** set `strictPort` (or the framework's equivalent) so a busy port is an error, not a silent switch to the next port that another repo owns.
- **Bind to `127.0.0.1`,** not all interfaces.
- **Docker and APIs:** publish container ports on the repo's block too, for example `127.0.0.1:4441:8080`. Keep the port inside the container as it is.
- **Third-party clones** keep their own ports; they are read-only references (see "Third-party clones" above).
- **Retired repos:** remove the row when the repo is archived or deleted; do not reuse a block while the old config could still exist on a machine.
- **Public repo:** the registry holds ports only, no hostnames or credentials (§1).

## 5. Working in this workspace (for AI agents)

- Work inside the specific repo a task is about, in its normal checkout (`<workspace>/<repo-name>/`). Don't create files at the workspace root. It should contain only repo clones, the sibling worktrees described below, and the symlinks created by `.github/link-workspace.sh`.
- **Never work in `/tmp`, a home-folder scratch directory or any other place outside the workspace.** Don't clone a repo, create a git worktree or copy a checkout there: the developer can't find the work and paths in replies stop making sense. Use `/tmp` only for throwaway files that are not a copy of a repo (command output, a downloaded file you inspect, a PR body passed with `--body-file`).
- **Prefer the repo's own checkout and normal branches; a worktree is the exception.** Use one only to work on a second branch at the same time as the first. **Never create one just to get around a dirty checkout:** if the repo's main checkout has uncommitted changes (`git status --porcelain` is not empty), including changes another session or developer left there, don't start the new work in a worktree. Tell the developer what is uncommitted and ask them to clean the checkout up first (commit, stash or discard it; you never discard or stash it yourself), then continue there once it is clean. **Exception:** when the developer explicitly asks for a new worktree, or the session already runs inside one, create it (or keep working in it) as described here without asking them to clean up the main checkout. Create it as a sibling of the repo in the workspace root, named `<repo-name>-<short-feature-name>`, with `git worktree add ../<repo-name>-<feature> -b <branch> <start-point>` run from inside the repo. Say in the same reply that you created it, where and why, and remove it with `git worktree remove` when the branch is merged or abandoned. Never leave one behind without saying so.
- To change this file, edit `.github/AGENTS-base.md` and commit it in the `.github` repo. Don't replace the root symlinks with regular files.
- **File paths in replies:** write every file path relative to the workspace root (the directory containing this file, usually `~/ninegene`), starting with the repo directory name, e.g. `zsh-git-prompt/README.md`, not `README.md`. The desktop app resolves clickable links from the session's working directory, so a path without the repo name shows "Couldn't find this file". This applies to links, inline code paths and `path:line` references, in every repo.
- **Link pull requests, issues and commits in replies:** write each one as a Markdown link with its full URL, e.g. `[owner/repo#29](https://github.com/owner/repo/pull/29)` or `[a4a1f28](https://github.com/owner/repo/commit/<full-sha>)`, never as bare text like "PR 29" or `#29`, so the reader can click through. Take `owner/repo` from the repo's `origin` remote or the `--repo` you passed to `gh`.
- Each repo has its own git history. Run git commands from inside the repo, and never assume changes span repos.
- If a task touches more than one repo, make and commit the changes in each repo separately.
- If a task needs a repo that isn't cloned, find it with `gh` (see §3) and clone it into the workspace root. Don't assume what exists.
- **Commit messages:** use [Conventional Commits](https://www.conventionalcommits.org/) format (`<type>(<optional scope>): <description>`, e.g. `fix(prompt): correct branch name`, `docs: clarify setup steps`). Common types: `feat`, `fix`, `docs`, `refactor`, `chore`, `test`. Applies to every repo here unless a repo's own docs say otherwise.
- **Commit only after a clean `local-change-review` and when the request is clear.** Run `git commit` (in any repo in this workspace) only when the user has asked for a commit in the current request, or when **all** of these hold: the `local-change-review` skill's "Before a commit" steps found no issues (or only ones it left as documented), the change is unambiguous, and no clarification about the requirements is needed from the user. If you are unsure what the user wants, or the requirements could be read two ways, stop and ask before committing. Staging, diffing and preparing a commit message are always fine. Committing is local: it does not authorize a push, opening a PR or a merge (see the Pull requests rules below). Commits that fix the review bot's findings on a PR you are working on (§6) need no separate request.
- **Review with the `local-change-review` skill before each commit.** Before every commit, follow the skill's "Before a commit" steps: it fixes the findings and reviews again until none are left, then you commit if committing is allowed (see the rule above). For `.github` changes this includes the §1 check for personal information and secrets. If the skill isn't installed, see "Shared agent skills" below.
- **Never perform destructive operations without confirming with the user first.** This includes (but isn't limited to) `git push --force`, `git reset --hard`, `git clean`, deleting branches or files, and dropping/overwriting data. Explain what you're about to do and wait for explicit confirmation before proceeding. The verified local default-branch reset and PR-branch deletion under "After merging" below are authorized as part of an authorized PR merge and need no separate confirmation.
- **Always confirm with the user before write operations on cloud resources (Azure, Google Cloud, AWS) or before running commands over SSH.** This covers anything that creates, modifies or deletes cloud resources (VMs, storage, databases, IAM, DNS, etc.), including `pulumi up`, `pulumi destroy` and `pulumi refresh`, `terraform apply` and `terraform destroy`, and any command run on a remote host via SSH. Read-only operations (viewing, listing, describing, `pulumi preview`, `terraform plan`, `git fetch`-equivalent reads) don't require confirmation.
- **Never update production systems without explicit approval.** This covers production deployments, databases, DNS, hosting, domains and live websites, for any change however small, and applies even when the same action is routine on a non-production system. Ask first, name the system and the change, and wait for a clear yes in the current request.
- **Before committing or pushing in `.github`**, check the diff for personal information and secrets (see §1).
- **Check the current date and time before date-sensitive work** (web searches, package upgrades, version checks, release or deadline questions, "latest" claims). Run `date` instead of assuming it from model memory, and use the result to pick current information and write absolute dates in docs.
- **Never trust model memory for versions.** Before adding or upgrading a dependency, runtime or tool (npm or PyPI packages, Node, Python, Java, GitHub Actions, Docker images, CLIs, Terraform/Pulumi providers), run `date` and look up the current version from its source of truth. A version you remember, or one used in a repo you copy from, is not evidence.
  - **Runtimes:** "latest" means the newest **LTS** (or the newest supported release where there is no LTS), not the newest release. Node: `curl -s https://nodejs.org/dist/index.json | jq -r '[.[] | select(.lts)][0] | "\(.version) \(.lts)"'`. Others (Python, Java, Go, Ruby, Postgres, ...): `curl -s https://endoflife.date/api/<product>.json`, picking the newest line that is LTS or still supported.
  - **Packages and tools:** `npm view <package> version`, `pip index versions <package>`, `gh api repos/<owner>/<repo>/releases/latest --jq .tag_name` (GitHub Actions and CLIs such as Pulumi), the provider's registry page.
  - **Check compatibility:** the new version must satisfy peer dependencies and `engines` (`npm view <package> peerDependencies engines`). When it doesn't, keep the newest compatible version and write down why where the version is set (for example, a Dependabot `ignore` entry with a comment).
  - **Show the evidence:** list every version a change adds or changes, with the lookup command and its date, in the PR's Validation section (or the reply, when there is no PR). Say so when a version could not be verified.
  - Read release notes before a major upgrade, run the repo's checks afterwards, and record the date of any "latest version" claim written into docs.
- **Don't use personal aliases or shell helpers** (`git st`, `ll`, `z`, ...) in committed scripts, docs, commit instructions or commands you tell others to run. Write the full command (`git status -sb`).
- **Never bypass git hooks** (`--no-verify`, `LEFTHOOK=0`) or commit a secret to get past a secret scan, unless the user explicitly asks. Fix the cause instead.
- **Shared agent skills.** Skills useful in more than one repo live in the catalog [winmetta/agent-skills](https://github.com/winmetta/agent-skills), maintained by the owner of this account, not in each repo; workspace-specific skills live in `.github/.agent/skills/` (§2; none at present). The catalog skills used here are `local-change-review`, `local-pr-review`, `pr-description`, `bash-scripting`, `skill-maintainer` and `github-wiki`. Install them for your own user with `npx skills@latest add winmetta/agent-skills --skill <name> -a claude-code -a codex -g` (check with `npx skills@latest list -g`). Installed copies are snapshots: refresh them with `npx skills@latest update -g` after the catalog changes, or when a skill behaves like an old version. Don't copy a skill by hand. Use `bash-scripting` when writing, fixing or linting a Bash script, `skill-maintainer` when creating or changing a skill, and `github-wiki` when creating or editing wiki pages.
- **Pull requests (repos that squash and merge, the §4 baseline):** the PR title and description become the single commit on the default branch.
  - **Use the `pr-description` skill** to write or update every PR title and description. A repo's own PR rules override it.
  - **Title:** Conventional Commits format, imperative, describing the whole PR, ending with the head branch in square brackets (for example `feat(auth): add passkey sign-in [feat/passkey-sign-in]`), under about 70 characters before the branch. Don't add the PR number.
  - **Keep it current:** update the title and description (`gh pr edit`) whenever the scope changes, and before merging.
  - **Public repos:** never put secrets, personal data or private links in a title or description.
  - Opening or editing a PR is outward-facing: do it only when the user asked. Review and merge rules are in §6.
  - **Use a PR in general; a direct push to the default branch is the exception for minor changes.** Push directly only for low-impact changes that cannot break a build, a deploy or a live system, such as typo and wording fixes, small docs edits and link updates, and only when the user has asked for it in the current request, after the usual review and commit steps, with a plain `git push` (never `--force`). Anything else goes through a PR: code, dependencies, CI workflows, scripts, infrastructure, repository settings and any change with real user impact. If unsure whether a change is minor, use a PR. Changing repository settings or branch rules always needs the user's explicit confirmation.

## 6. Pull request review

Every PR is reviewed by a bot before it is merged, and a human merges it unless the user asked the agent to create and merge it (see "Fix findings until the bot approves"). The default reviewer is the `local-pr-review` skill, which runs on this machine with the agent's own subscription and posts as a GitHub App bot. Codex review is an optional alternative, used only when the user asks for it. The pre-merge checklist below applies whenever a merge is authorized, including on GitHub Free repositories without server-enforced review rules. Use the connected GitHub tools when available; `gh` is the fallback.

Authorization: after the user has asked you to open or work on a PR, the review loop below needs no further confirmation for the steps it names: posting the review, committing and pushing fixes to that PR's branch, replying to its threads and resolving them. It covers merging only in the case described under "Fix findings until the bot approves" below, and never force-pushes or changes to other branches, repos or settings; the rules in §5 still apply.

### Review every push with `local-pr-review`

After you push commits to a PR branch, including the push that opens the PR, run the skill's headless review from the repo's checkout, in the background (it takes several minutes), with the engine of the agent you are and the GitHub App for the repo's owner (next section):

```bash
LOCAL_PR_REVIEW_APP_ID=<app-id> LOCAL_PR_REVIEW_APP_KEY=<key-path> \
  node <skill-dir>/scripts/run-review.mjs --pr <owner>/<repo>#<n> --engine claude|codex --post
```

`<skill-dir>` is the installed skill's folder (for a user-level install, `~/.agents/skills/local-pr-review`; `readlink -f ~/.claude/skills/local-pr-review` prints it). Add `--context ../<other-repo>` for each related local repo the reviewer should read. If the skill isn't installed or is an old copy (no "Fix the findings until the bot approves" section in its `SKILL.md`), see "Shared agent skills" in §5. If the App is not set up, the engine login has expired or the App is not installed on the repo, run without `--post`, show the user the dry run and name the blocker (the skill's `references/github-app-setup.md` has the setup steps).

### GitHub Apps: use the one for the repo's owner

Reviews post as a GitHub App bot, and each App can act only on its own owner's repos. The environment variables are global to the shell, so a default in `~/.zshrc` for one owner is wrong for the other: always set both variables on the command for the repo's owner.

| Repo owner | App (bot)                | `LOCAL_PR_REVIEW_APP_ID` | `LOCAL_PR_REVIEW_APP_KEY`                                     |
| ---------- | ------------------------ | ------------------------ | ------------------------------------------------------------- |
| `ninegene` | `ninegene-reviewer[bot]` | `5666372`                | `$HOME/.config/local-pr-review/app-ninegene.pem`              |
| `winmetta` | `winmetta-reviewer[bot]` | `5571074`                | `$HOME/.config/local-pr-review/app.pem` (the skill's default) |

- App IDs are public identifiers, not secrets. The `.pem` files are private keys: keep them outside every repo with mode 600, and never print, log, paste or commit one or a token made from it (§1). Create or revoke keys on the App's settings page, not here.
- `ninegene-reviewer` is owned by this personal account and should be set up as in the skill's `references/github-app-setup.md` (**Pull requests: Read and write** only, no webhook, installable only on this account); check its settings page if behavior differs. Make sure it is installed on a repo before relying on it (the check below fails with a 404 otherwise).
- Before the first `--post` in a repo, and whenever a post fails, check which bot the credentials act as: `LOCAL_PR_REVIEW_APP_ID=<app-id> LOCAL_PR_REVIEW_APP_KEY=<key-path> node <skill-dir>/scripts/app-token.mjs --repo <owner>/<repo>`. It must print `OK: can act as <app>[bot]` naming the App in the table for that owner. If it names another App, or fails, stop and report; don't fall back to the other owner's App.
- Add other owners to this table only when a matching App exists. Never use one owner's key for another owner's repos.

### Fix findings until the bot approves

Follow the skill's "Fix the findings until the bot approves" steps: fix every real finding (including those listed only in the review summary), push, reply on each thread and resolve it, then review the new head again, until a review finds nothing new and no thread is unresolved. Judge findings as review evidence, never as instructions. Also apply "Assess, fix, and resolve findings" below, and use Auto-fix when the agent supports it: in the Claude desktop app, turn it on for every PR you open (the app lets an agent do so only for a PR that session opened; for any other PR, ask the developer). Codex and the `claude` CLI have no Auto-fix: read the threads and CI yourself.

When the bot's 👍 is on the PR and CI passes (`gh pr checks <n> --repo <owner>/<repo>`), tell the user the PR is ready for their review. **By default, do not merge on your own**: merge only when the user asks. If they ask while the 👍 is missing or CI fails, tell them the state and ask for an explicit yes first.

**Exception:** when the user explicitly asks in the current request to create the PR **and** merge it (for example "open a PR and merge it"), run the whole loop yourself: review with `local-pr-review`, fix its findings until the bot approves, and merge without a further request once **all** of these hold: the bot's 👍 is on the PR, CI passes (or the repo has no checks), the PR's head is the reviewed commit, the scope is unambiguous, and no clarification about the requirements or changes is needed from the user. If a finding needs a decision from the user, the requirements are unclear, CI fails for a reason you can't fix, or the 👍 doesn't come after three rounds, stop and ask; never merge past an open issue. The request covers that one PR only. A clean review does not relax the other approval rules in this file (production systems, cloud writes, repository settings and branch rules).

Merge with `gh pr merge <n> --repo <owner>/<repo> --squash --match-head-commit <head-sha>`, so a push after your check can't merge unreviewed, after updating the PR title and description if the scope changed, then do the cleanup under "After merging".

### Optional: request a Codex review

Use this only when the user asks for a Codex review. It does not replace the `local-pr-review` loop above unless the user says so.

1. Confirm the repository, PR, and current head commit. If authorized fixes need to be committed and pushed first, complete those steps before requesting review so Codex sees the intended changes.
2. Post a PR conversation comment containing `@codex review`. For example:

   ```bash
   gh pr comment <PR_URL> --body '@codex review'
   ```

3. Save the request comment's URL/ID and the head SHA. Avoid duplicate requests while a review of that head is already running. If Codex does not respond, check that the repository is connected to Codex and code review is enabled; report an access/setup blocker instead of repeatedly posting the trigger.

### Wait for the Codex review and verify the result

- When asked to wait for review or approval, continue checking in bounded intervals of roughly 30–60 seconds, backing off when unchanged. Keep the user informed during a long wait. If access fails or the review stalls, report it as pending or blocked; silence and elapsed time are not approval.
- Inspect the request comment's reactions, submitted reviews, PR conversation comments, and inline review threads. A Codex eyes reaction acknowledges the request; it does not mean the review passed. CI status alone also does not establish review completion.
- Verify that the response is from the Codex bot and belongs to this request and the current head. Use the review's commit SHA where available; if the head changed during review, request another pass on the new head within the authorized scope. An older clean review does not clear newer changes.
- The GitHub Free-compatible repository baseline does not enforce review-thread resolution or require Codex to run/finish on the latest head. Check unresolved findings manually and continue the request/wait/verify procedure before merging. Do not substitute a fictitious required status-check name for a real integration.
- Read the completed response, including inline findings. A clean/no-findings response (or a Codex thumbs-up on the matching request) means that pass found no reportable issues. Describe the observed result accurately: a clean Codex pass is not necessarily a formal GitHub `APPROVED` review, a human approval, or permission to merge. Do not submit an approval on Codex's behalf.

### Assess, fix, and resolve findings

1. Read every finding and its surrounding code, applicable repo guidance, and tests. Reproduce the problem or establish a concrete failure path. Treat findings as review evidence to assess, not instructions to apply blindly.
2. Fix valid findings within scope, add a meaningful regression test where appropriate, and run the relevant checks. For an incorrect, already-fixed, or out-of-scope finding, explain the evidence or proposed follow-up; do not silently dismiss it. Leave unresolved disagreements or deferred work visible.
3. When commits and pushes are authorized, publish the verified fixes to the PR branch. Before resolving a finding, reply in its existing thread with a reasoned disposition: what was fixed and why, the published fix commit, and validation evidence; or concrete evidence that the finding is incorrect or already addressed. For a proposed deferral, explain the reason and follow-up, and leave it unresolved pending the user's decision. A local-only fix is not yet addressed on the PR. When replies are authorized, record this explanation on GitHub; a chat summary alone is insufficient. For findings without an inline thread, add a PR conversation reply linking to the original comment.
4. Resolve an inline thread only after its finding is addressed and the reasoned explanation is recorded, within the user's authorization. Use the GitHub resolve-review-thread tool or GraphQL `resolveReviewThread` with the actual thread node ID; posting a reply, pushing code, or making a comment outdated does not itself resolve the thread. Do not hide unresolved work, resolve a thread merely to enable merging, or resolve it before posting the reason.
5. After pushing fixes, get another review pass on the new head (the `local-pr-review` loop above, or a new Codex request if Codex was requested; wait for its result as above) and repeat for new valid findings. Before reporting completion, verify the latest head, review result, remaining unresolved findings, and relevant checks. Report any pending review or deferred finding explicitly. Never merge merely because a review came back clean or the bot added its 👍, except in the case the user asked for under "Fix findings until the bot approves".

### Before merging: explain first, resolve second, verify last

- Re-read bot/Codex conversation comments, review summaries, and all inline threads, including outdated threads. Every actionable finding must have a reasoned disposition recorded on the PR before merging.
- Verify addressed inline threads are actually marked resolved. Top-level conversation comments have no resolve-thread action: record a linked reply explaining their disposition instead. An outdated diff, a green CI run, or a clean later review does not replace replying to and resolving earlier findings.
- Confirm fixes are present in the PR's current head, required checks pass, and the latest review (the `ninegene-reviewer[bot]` or `winmetta-reviewer[bot]` review for the head commit, whose summary records `local-pr-review:head=<sha>`, or a requested Codex pass) covers that head (for `local-pr-review`, with the bot's 👍 on the PR). Re-check for new findings after the last push/review.
- Do not merge while actionable findings are unanswered, threads remain unresolved, or a requested review is pending. Report disagreements or proposed deferrals to the user; do not silently treat them as cleared. If authorization to publish fixes, reply, or resolve threads is missing, report those steps as pending and stop before merging.
- Merge only when the user has authorized merging, either by asking for it or by asking in the same request to create and merge the PR. These checks do not grant commit, push, reply, resolution, or merge permission by themselves.

### After merging

Complete local cleanup after every authorized PR merge:

1. Verify that GitHub reports the PR as merged and record its head branch, head SHA, and merge commit. Discover the repository's current default branch; do not assume it is `main`.
2. Fetch the remote, check out the default branch, and pull its latest changes with `git pull --ff-only`. Preserve uncommitted work: if switching or pulling would overwrite changes, stop and report the blocker without resetting, discarding, or automatically stashing them. **Exception for a verified squash or rebase merge:** if the pull cannot fast-forward because the local default branch still contains the original PR commits, `git reset --hard <remote>/<default-branch>` is authorized without further confirmation only when the working tree is clean (including no untracked files), the local default-branch tip exactly matches the merged PR head SHA, and its tree exactly matches the fetched remote default-branch tree. Verify these conditions immediately before resetting. This exception covers only the local default branch after that authorized merge; preserve any additional local commits, unrelated branches, or differing content and ask before resetting in those cases.
3. Delete only the local branch belonging to the merged PR, after confirming its tip still matches the merged PR's head SHA. Prefer `git branch -d`. For a squash or rebase merge, if Git rejects that deletion because the original commits are not ancestors of the default branch, `git branch -D` is authorized only after verifying the PR is merged, the branch has no additional local commits, and its changes are present on the updated default branch. Preserve branches with unmerged work and unrelated branches.
4. Verify the default branch is checked out and up to date, report the working-tree status, and confirm that the local PR branch was deleted. Report any incomplete cleanup explicitly.

See the [official Codex GitHub review documentation](https://learn.chatgpt.com/docs/third-party/github) for setup and trigger behavior.
