#!/bin/sh
# Set up zsh-config on this machine: make ~/.zshrc load init.zsh from this repo.
#
#   git clone https://github.com/OmBudhiraja/zsh-config.git ~/code/p/zsh-config
#   ~/code/p/zsh-config/install.sh
#
# Safe to run more than once. If you move the repo, run it again from the new
# location and it updates ~/.zshrc. Backs up ~/.zshrc before any change.

set -eu

REPO_DIR=$(cd "$(dirname "$0")" && pwd -P)
INIT="$REPO_DIR/init.zsh"
ZSHRC="${ZDOTDIR:-$HOME}/.zshrc"
BEGIN='# >>> zsh-config >>>'
END='# <<< zsh-config <<<'
# Unmarked line from older setups, e.g.: source ~/code/p/zsh-config/init.zsh
LEGACY_RE='^[[:space:]]*(source|\.)[[:space:]].*zsh-config/init\.zsh'

if [ ! -f "$INIT" ]; then
  echo "error: $INIT not found; run this script from inside the zsh-config repo." >&2
  exit 1
fi

if ! command -v zsh >/dev/null 2>&1; then
  echo "warning: zsh is not installed; ~/.zshrc will only take effect once it is." >&2
fi

# Refer to the repo relative to $HOME when possible.
case "$REPO_DIR" in
  "$HOME"/*) REPO_REF="\$HOME/${REPO_DIR#"$HOME"/}" ;;
  *)         REPO_REF="$REPO_DIR" ;;
esac

BLOCK_FILE=$(mktemp "${TMPDIR:-/tmp}/zsh-config-block.XXXXXX")
NEW_FILE=$(mktemp "${TMPDIR:-/tmp}/zsh-config-zshrc.XXXXXX")
trap 'rm -f "$BLOCK_FILE" "$NEW_FILE"' EXIT

cat > "$BLOCK_FILE" <<EOF
$BEGIN
# Shell setup: prompt, completion, history, key bindings. Managed by install.sh.
# Add extra completion folders to fpath BEFORE this block.
if [[ -r "$REPO_REF/init.zsh" ]]; then
  source "$REPO_REF/init.zsh"
else
  print -u2 "zsh-config: not found at $REPO_REF; run install.sh from its new location"
fi
$END
EOF

backup() {
  BACKUP="$ZSHRC.bak-$(date +%Y%m%d-%H%M%S)"
  cp -p "$ZSHRC" "$BACKUP"
}

if [ ! -f "$ZSHRC" ]; then
  cp "$BLOCK_FILE" "$ZSHRC"
  echo "Created $ZSHRC that loads zsh-config from $REPO_DIR."

elif grep -qxF "$BEGIN" "$ZSHRC"; then
  # Managed block present: rewrite it only if it differs from what we'd write.
  awk -v b="$BEGIN" -v e="$END" '$0==b{f=1} f{print} $0==e{f=0}' "$ZSHRC" | cmp -s - "$BLOCK_FILE" && {
    echo "Already set up: $ZSHRC loads zsh-config from $REPO_DIR. Nothing changed."
    exit 0
  }
  awk -v b="$BEGIN" -v e="$END" -v bf="$BLOCK_FILE" '
    function block() { while ((getline l < bf) > 0) print l; close(bf) }
    $0==b { block(); skip=1; next }
    skip && $0==e { skip=0; next }
    !skip { print }
  ' "$ZSHRC" > "$NEW_FILE"
  backup; cat "$NEW_FILE" > "$ZSHRC"
  echo "Updated zsh-config in $ZSHRC to load from $REPO_DIR (backup: $BACKUP)."

elif grep -Eq "$LEGACY_RE" "$ZSHRC"; then
  # Older unmarked line: replace it in place with the managed block.
  awk -v re="$LEGACY_RE" -v bf="$BLOCK_FILE" '
    function block() { while ((getline l < bf) > 0) print l; close(bf) }
    $0 ~ re { if (!done) { block(); done=1 } next }
    { print }
  ' "$ZSHRC" > "$NEW_FILE"
  backup; cat "$NEW_FILE" > "$ZSHRC"
  echo "Replaced the old zsh-config line in $ZSHRC (backup: $BACKUP)."

else
  # Put it at the top, so your own aliases and settings further down win.
  { cat "$BLOCK_FILE"; echo; cat "$ZSHRC"; } > "$NEW_FILE"
  backup; cat "$NEW_FILE" > "$ZSHRC"
  echo "Added zsh-config to the top of $ZSHRC (backup: $BACKUP)."
fi

if grep -Eq '^[[:space:]]*(source|\.)[[:space:]].*oh-my-zsh\.sh' "$ZSHRC"; then
  echo "warning: $ZSHRC still loads Oh My Zsh. Remove that line (and ZSH=, ZSH_THEME=, plugins=)," >&2
  echo "         otherwise both set up the shell." >&2
fi

echo "Done. Open a new terminal to use it."
