DOTFILES_DIR := $(shell pwd)

# ─── Bootstrap ────────────────────────────────────────────────────────────────

.PHONY: bootstrap
bootstrap: ## Run full bootstrap (brew, dotfiles, git, SSH, Claude config, dev tools)
	bash bootstrap/bootstrap.sh

.PHONY: brew
brew: ## Install Homebrew (macOS) and the personal Brewfile
	bash bootstrap/setup-brew.sh

.PHONY: link
link: ## Symlink shell, git and SSH config into ~ (existing files backed up)
	bash bootstrap/setup-dotfiles.sh

.PHONY: claude
claude: ## Link personal Claude Code config (rules, agents, commands, hooks, skills) into ~/.claude
	bash bootstrap/setup-claude.sh

.PHONY: dev-tools
dev-tools: ## Install dev tools (uv, llm) and symlink configs
	bash bootstrap/setup-dev-tools.sh

.PHONY: my-scripts
my-scripts: ## Clone my-scripts repo to ~/Documents/personal/codebase/my-scripts
	bash bootstrap/setup-my-scripts.sh

.PHONY: homelab
homelab: ## Clone and set up k3s-homelab (Ubuntu homelab laptop only)
	bash bootstrap/setup-homelab.sh

HOMELAB_IP ?= 192.168.29.200

.PHONY: hosts
hosts: ## Write *.lab.hiteshp.in entries to /etc/hosts (sudo; HOMELAB_IP=192.168.29.200)
	HOMELAB_IP=$(HOMELAB_IP) bash bootstrap/setup-homelab-client.sh hosts

.PHONY: kubeconfig-homelab
kubeconfig-homelab: ## Copy the homelab k3s kubeconfig to ~/.kube/homelab.yaml
	bash bootstrap/setup-homelab-client.sh kubeconfig

# ─── AI Tools ────────────────────────────────────────────────────────────────

.PHONY: install-aider
install-aider: ## Install aider via uv
	uv tool install --force --python python3.12 --with pip aider-chat@latest

KEY ?= ""

.PHONY: set-ai-key
set-ai-key: ## Set LiteLLM master key for llm and aider (usage: make set-ai-key KEY=<master-key>)
	@if [ -z "$(KEY)" ]; then \
	  echo "Error: pass the key — make set-ai-key KEY=<master-key>"; exit 1; \
	fi
	@AI_KEY='$(KEY)' python3 -c "\
import json, os, re; \
key = os.environ['AI_KEY']; \
f = os.path.expanduser('~/.config/io.datasette.llm/keys.json'); \
os.makedirs(os.path.dirname(f), exist_ok=True); \
keys = json.load(open(f)) if os.path.exists(f) else {}; \
keys['openai'] = key; \
json.dump(keys, open(f, 'w'), indent=2); \
print('llm key set'); \
shell = os.environ.get('SHELL', ''); \
p = os.path.expanduser('~/.zshrc.local' if shell.endswith('zsh') else '~/.bashrc.local'); \
lines = open(p).read().splitlines() if os.path.exists(p) else []; \
line = 'export OPENAI_API_KEY=' + key; \
found = any(l.startswith('export OPENAI_API_KEY=') for l in lines); \
lines = [line if l.startswith('export OPENAI_API_KEY=') else l for l in lines] if found else lines + [line]; \
open(p, 'w').write(os.linesep.join(lines) + os.linesep); \
os.chmod(p, 0o600); \
print('OPENAI_API_KEY', 'updated in' if found else 'added to', p)"
	@echo "Run: source ~/.bashrc (or ~/.zshrc) to apply in current shell"

# ─── Symlinks ─────────────────────────────────────────────────────────────────

.PHONY: symlink-aider
symlink-aider: ## Symlink .aider.conf.yml to ~/
	@if [ -L ~/.aider.conf.yml ]; then \
	  echo "already symlinked"; \
	elif [ -f ~/.aider.conf.yml ]; then \
	  echo "file already exists (not a symlink — skipping)"; \
	else \
	  ln -s $(DOTFILES_DIR)/config/aider/.aider.conf.yml ~/.aider.conf.yml; \
	  echo "symlinked"; \
	fi

.PHONY: symlink-llm
symlink-llm: ## Symlink llm extra-openai-models.yaml to ~/.config/io.datasette.llm/
	@mkdir -p ~/.config/io.datasette.llm
	@if [ -L ~/.config/io.datasette.llm/extra-openai-models.yaml ]; then \
	  echo "already symlinked"; \
	elif [ -f ~/.config/io.datasette.llm/extra-openai-models.yaml ]; then \
	  echo "file already exists (not a symlink — skipping)"; \
	else \
	  ln -s $(DOTFILES_DIR)/config/llm/extra-openai-models.yaml ~/.config/io.datasette.llm/extra-openai-models.yaml; \
	  echo "symlinked"; \
	fi

# ─── Help ─────────────────────────────────────────────────────────────────────

.PHONY: help
help: ## Show this help
	@grep -E '^[a-zA-Z_-]+:.*##' $(MAKEFILE_LIST) \
	  | awk 'BEGIN {FS = ":.*##"}; {printf "  \033[36m%-20s\033[0m %s\n", $$1, $$2}'

.DEFAULT_GOAL := help
