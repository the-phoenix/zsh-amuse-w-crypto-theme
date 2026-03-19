#!/usr/bin/env bash
# install.sh - install amuse-w-crypto zsh theme into Oh My Zsh or custom Zsh theme dir.

set -euo pipefail

THEME_FILE="amuse-w-crypto.zsh-theme"
CRYPTO_LIB="crypto.zsh"

function info { echo "[INFO] $*"; }
function error { echo "[ERROR] $*" >&2; exit 1; }

# Default install directory
ZSH_CUSTOM=${ZSH_CUSTOM:-"$HOME/.oh-my-zsh/custom"}
TARGET_DIR="$ZSH_CUSTOM/themes"
LIB_DIR="$ZSH_CUSTOM/lib"

if [[ ! -d $TARGET_DIR ]]; then
    info "Could not find Oh My Zsh theme directory at '$TARGET_DIR'."
    read -rp "Enter directory to install theme into [${TARGET_DIR}]: " input_dir
    TARGET_DIR="${input_dir:-$TARGET_DIR}"
fi

mkdir -p "$TARGET_DIR"

cp -v "$THEME_FILE" "$TARGET_DIR/" || error "Failed to copy $THEME_FILE"
mkdir -p "$LIB_DIR"
cp -v "$CRYPTO_LIB" "$LIB_DIR/" || error "Failed to copy $CRYPTO_LIB"

info "Installed theme to $TARGET_DIR and crypto library to $LIB_DIR"

cat <<EOF
Next steps:
1. Set ZSH_THEME="amuse-w-crypto" in ~/.zshrc
2. Ensure crypto-price-cli is installed and API key is set in env vars.
3. Run: source ~/.zshrc
EOF

echo "Done."
