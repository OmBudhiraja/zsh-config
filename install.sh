#!/bin/sh
# Set up zsh-config on this machine: make ~/.zshrc load init.zsh from this repo.
#
#   git clone https://github.com/OmBudhiraja/zsh-config.git ~/code/p/zsh-config
#   ~/code/p/zsh-config/install.sh
#
# Safe to run more than once. Backs up an existing ~/.zshrc before changing it.

set -eu

REPO_DIR=$(cd "$(dirname "$0")" && pwd -P)
INIT="$REPO_DIR/init.zsh"
ZSHRC="${ZDOTDIR:-$HOME}/.zshrc"

if [ ! -f "$INIT" ]; then
  echo "error: $INIT not found; run this script from inside the zsh-config repo." >&2
  exit 1
fi

if ! command -v zsh >/dev/null 2>&1; then
  echo "warning: zsh is not installed; ~/.zshrc will only take effect once it is." >&2
fi

# Write the path relative to $HOME when possible, so the line reads naturally.
case "$INIT" in
  "$HOME"/*) INIT_REF="\$HOME/${INIT#"$HOME"/}" ;;
  *)         INIT_REF="$INIT" ;;
esac
SOURCE_LINE="source \"$INIT_REF\""

if [ -f "$ZSHRC" ] && grep -q "zsh-config/init.zsh" "$ZSHRC"; then
  echo "Already set up: $ZSHRC loads zsh-config. Nothing changed."
else
  BLOCK="# Shell setup: prompt, completion, history, key bindings ($REPO_DIR).
# Add extra completion folders to fpath BEFORE this line.
$SOURCE_LINE
"
  if [ -f "$ZSHRC" ]; then
    BACKUP="$ZSHRC.bak-$(date +%Y%m%d-%H%M%S)"
    cp -p "$ZSHRC" "$BACKUP"
    # Put it at the top, so your own aliases and settings further down win.
    { printf '%s\n' "$BLOCK"; cat "$BACKUP"; } > "$ZSHRC"
    echo "Added zsh-config to the top of $ZSHRC (backup: $BACKUP)."
  else
    printf '%s' "$BLOCK" > "$ZSHRC"
    echo "Created $ZSHRC that loads zsh-config."
  fi
fi

if [ -f "$ZSHRC" ] && grep -Eq '^[[:space:]]*(source|\.)[[:space:]].*oh-my-zsh\.sh' "$ZSHRC"; then
  echo "warning: $ZSHRC still loads Oh My Zsh. Remove that line (and ZSH=, ZSH_THEME=, plugins=)," >&2
  echo "         otherwise both set up the shell." >&2
fi

echo "Done. Open a new terminal to use it."
