#!/usr/bin/env bash
set -euo pipefail

apt-get update
apt-get install -y --no-install-recommends \
  git curl ca-certificates build-essential x11-apps zsh
rm -rf /var/lib/apt/lists/*

curl -LsSf https://astral.sh/uv/install.sh | sh

if [ ! -d "${HOME}/.oh-my-zsh" ]; then
  RUNZSH=no CHSH=no sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
fi

ZSH_CUSTOM="${HOME}/.oh-my-zsh/custom"

[ -d "${ZSH_CUSTOM}/plugins/zsh-autosuggestions" ] || \
  git clone --depth 1 https://github.com/zsh-users/zsh-autosuggestions \
    "${ZSH_CUSTOM}/plugins/zsh-autosuggestions"

[ -d "${ZSH_CUSTOM}/plugins/zsh-syntax-highlighting" ] || \
  git clone --depth 1 https://github.com/zsh-users/zsh-syntax-highlighting \
    "${ZSH_CUSTOM}/plugins/zsh-syntax-highlighting"

grep -qF 'zsh-autosuggestions' "${HOME}/.zshrc" || \
  sed -i 's/^plugins=(git)/plugins=(git zsh-autosuggestions zsh-syntax-highlighting)/' "${HOME}/.zshrc"

chsh -s /usr/bin/zsh root

# Claude Code
npm install -g @anthropic-ai/claude-code

# OpenCode
curl -fsSL https://opencode.ai/install | bash
ln -sf "${HOME}/.local/bin/opencode" /usr/local/bin/opencode 2>/dev/null || \
  ln -sf "${HOME}/.opencode/bin/opencode" /usr/local/bin/opencode 2>/dev/null || true

# uv tools
export PATH="${HOME}/.local/bin:${PATH}"
uv tool install huggingface_hub
