# dotfiles

Personal machine bootstrap and configuration management system. Automates the setup of a new macOS or Linux development environment.

## Quick Start

```bash
git clone git@github.com:HiteshRepo/dotfiles.git
cd dotfiles
make bootstrap
```

## What Gets Set Up

| Step | Script | What it does |
|------|--------|--------------|
| 1 | `setup-brew.sh` | Installs Homebrew (macOS) and `config/brew/Brewfile` |
| 2 | `setup-dotfiles.sh` | Symlinks shell, git and SSH config into `~`; creates the untracked `.local` files |
| 3 | `setup-git.sh` | Installs git, sets global `user.name` / `user.email` |
| 4 | `setup-github-known-hosts.sh` | Adds GitHub's SSH host key to `~/.ssh/known_hosts` |
| 5 | `setup-ssh-key.sh` | Generates an Ed25519 SSH key and adds it to the agent |
| 6 | `setup-claude.sh` | Links personal Claude Code rules, agents, commands, hooks and skills into `~/.claude` |
| 7 | `setup-my-scripts.sh` | Clones `my-scripts` |
| 8 | `setup-dev-tools.sh` | Installs `ffmpeg`, `uv`, `llm`, and `aider`; symlinks their configs |

All scripts are idempotent — safe to re-run on an existing machine.

## Managed Config

| Repo source | Destination | How |
|---|---|---|
| `config/shell/bashrc` | `~/.bashrc` | symlink |
| `config/shell/bash_profile` | `~/.bash_profile` | symlink (loads `~/.bashrc` in login shells) |
| `config/shell/zshrc` | `~/.zshrc` | symlink |
| `config/git/gitconfig` | `~/.gitconfig` | symlink |
| `config/ssh/config` | `~/.ssh/config` | symlink (hosts only, no keys) |
| `bin/claude-session-cleaner.sh` | `~/claude-session-cleaner.sh` | symlink |
| `config/claude/{rules,agents,commands,hooks,scripts}` | `~/.claude/…` | symlink per folder |
| `config/claude/skills/<name>` | `~/.claude/skills/<name>` | symlink per skill |
| `config/claude/settings.json` | `~/.claude/settings.json` | copied once (Claude Code writes to it) |
| `config/brew/Brewfile` | — | `make brew` |
| `config/homelab/hosts` | `/etc/hosts` | `make hosts` writes a marked block |

Existing files are moved aside as `<file>.pre-dotfiles.<timestamp>`, never deleted.

### What stays out of this repo

This repo is personal. Secrets and anything from work go in untracked files that the managed config sources:

| File | For |
|---|---|
| `~/.bashrc.local` / `~/.zshrc.local` | API keys (`OPENAI_API_KEY`, …), work cloud logins, aliases, `GOPRIVATE` |
| `~/.gitconfig.local` | Work identity, e.g. an `includeIf "gitdir:~/Documents/workspace/"` block |
| `~/.ssh/config.local` | Work SSH hosts |
| `~/.claude/skills/<work-skill>` | Work skills, as plain folders beside the linked ones |

`config/shell/bashrc.local.example` shows the layout. Also never tracked: SSH keys, kubeconfigs, Claude session transcripts, work plugins and MCP servers.

## Homelab Client Access

```bash
make hosts                 # *.lab.hiteshp.in → 192.168.29.200 in /etc/hosts (sudo)
make hosts HOMELAB_IP=192.168.1.200   # on the Airtel network
make kubeconfig-homelab    # scp the k3s kubeconfig to ~/.kube/homelab.yaml
kh get nodes               # alias for kubectl --kubeconfig ~/.kube/homelab.yaml
```

The homelab kubeconfig is kept separate from `~/.kube/config` so it doesn't mix with work clusters.

## Optional: Homelab Setup

For the Ubuntu homelab laptop only, run after `bootstrap`:

```bash
make homelab
```

This clones `git@github.com:HiteshRepo/k3s-homelab.git` into `~/workspace/k3s-homelab`.

## LLM & AI Tool Configuration

After bootstrap, set the LiteLLM master key once:

```bash
make set-ai-key KEY=<master-key>
```

This writes the key to `~/.config/io.datasette.llm/keys.json` and exports `OPENAI_API_KEY` from `~/.bashrc.local` (or `~/.zshrc.local`), never from the tracked shell files.

### Config symlinks

| Repo source | Symlink destination |
|---|---|
| `config/llm/extra-openai-models.yaml` | `~/.config/io.datasette.llm/extra-openai-models.yaml` |
| `config/aider/.aider.conf.yml` | `~/.aider.conf.yml` |

`llm` connects directly to `https://litellm.lab.hiteshp.in`. `aider` connects to `http://localhost:4000/v1` and requires a port-forward first:

```bash
kubectl port-forward svc/litellm 4000:4000 -n <namespace>
```

### Available models

| Provider | Model |
|----------|-------|
| OpenAI | `gpt-4o`, `gpt-4o-mini` |
| Anthropic | `claude-opus-4-5`, `claude-sonnet-4-5` |
| Ollama (local) | `ollama/llama3.2:3b`, `ollama/qwen2.5:3b`, `ollama/phi3.5` |

```bash
llm models list              # verify available models
llm -m gpt-4o "Hello"        # test a model
```

## Make Targets

```
make bootstrap           Run full bootstrap
make brew                Install Homebrew and the Brewfile
make link                Symlink shell, git and SSH config into ~
make claude              Link personal Claude Code config into ~/.claude
make dev-tools           Install ffmpeg, uv, llm, aider and symlink configs
make my-scripts          Clone my-scripts
make homelab             Clone k3s-homelab (Ubuntu homelab only)
make hosts               Write homelab entries to /etc/hosts
make kubeconfig-homelab  Copy the homelab kubeconfig to ~/.kube/homelab.yaml
make install-aider       Install aider via uv (python3.12)
make set-ai-key          Set LiteLLM key (usage: make set-ai-key KEY=<key>)
make symlink-aider       Symlink .aider.conf.yml to ~/
make symlink-llm         Symlink extra-openai-models.yaml to ~/.config/io.datasette.llm/
make help                Show all targets
```
