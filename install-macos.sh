#!/bin/bash
# ============================================================================
# macOS install script — converted from TaiPhamD/zsh_addons/install.sh
# ============================================================================
set -e

echo "=== macOS zsh setup ==="

# --- Pre-flight checks ------------------------------------------------------
if ! command -v zsh >/dev/null 2>&1; then
    echo "zsh not found. macOS ships with zsh — check your PATH."
    echo "If missing, install via Homebrew: brew install zsh"
    exit 1
fi

ZSH_PATH=$(command -v zsh)

# --- Oh My Zsh --------------------------------------------------------------
if [ ! -d "$HOME/.oh-my-zsh" ]; then
    echo "Installing Oh My Zsh..."
    sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
else
    echo "Oh My Zsh already installed."
fi

# --- Plugins ----------------------------------------------------------------
if [ ! -d "$HOME/.oh-my-zsh/custom/plugins/zsh-syntax-highlighting" ]; then
    echo "Installing zsh-syntax-highlighting..."
    git clone --depth 1 https://github.com/zsh-users/zsh-syntax-highlighting.git \
        "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-syntax-highlighting"
else
    echo "zsh-syntax-highlighting already installed."
fi

if [ ! -d "$HOME/.oh-my-zsh/custom/plugins/zsh-autosuggestions" ]; then
    echo "Installing zsh-autosuggestions..."
    git clone --depth 1 https://github.com/zsh-users/zsh-autosuggestions.git \
        "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-autosuggestions"
else
    echo "zsh-autosuggestions already installed."
fi

# --- FZF --------------------------------------------------------------------
if [ ! -d "$HOME/.fzf" ]; then
    echo "Installing fzf..."
    git clone --depth 1 https://github.com/junegunn/fzf.git "$HOME/.fzf"
    "$HOME/.fzf/install" --all --no-bash --no-fish --no-powerline
else
    echo "fzf already installed."
fi

# --- Install .zshrc ---------------------------------------------------------
ZSHRC_SRC="$(dirname "$0")/zshrc-macos"
if [ ! -f "$ZSHRC_SRC" ]; then
    echo "ERROR: zshrc-macos not found next to this script."
    exit 1
fi

if [ -f "$HOME/.zshrc" ]; then
    TIMESTAMP=$(date +"%Y%m%d%H%M%S")
    echo "Backing up existing ~/.zshrc to ~/.zshrc.bak.${TIMESTAMP}"
    mv "$HOME/.zshrc" "$HOME/.zshrc.bak.${TIMESTAMP}"
fi

cp "$ZSHRC_SRC" "$HOME/.zshrc"
echo "Installed ~/.zshrc"

# --- Change shell to zsh ----------------------------------------------------
read -p "Change default shell to zsh? (y/n): " response
if [[ "$response" =~ ^[Yy]$ ]]; then
    if command -v chsh >/dev/null 2>&1; then
        chsh -s "$ZSH_PATH"
        if [ $? -eq 0 ]; then
            echo "Shell changed to zsh. May require re-login."
        else
            echo "Failed to change shell."
            exit 1
        fi
    else
        echo "chsh not available."
        exit 1
    fi
else
    echo "Shell change skipped."
fi

echo ""
echo "=== Done! ==="
echo "Start a new terminal or run: exec zsh"
