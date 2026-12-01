# zsh-config: the parts of Oh My Zsh I actually use, without the framework,
# the `omz` command or auto-updates.
#
# Usage, in ~/.zshrc (replacing the oh-my-zsh lines):
#   fpath=(... extra completion dirs ... $fpath)   # optional, must come first
#   source ~/code/p/zsh-config/init.zsh
#
# Files in lib/ and themes/ are verbatim copies from Oh My Zsh (MIT, see
# LICENSE), so they can be diffed against upstream. This loader replaces
# oh-my-zsh.sh.

# Folder this file lives in.
ZSH_CONFIG_DIR="${${(%):-%x}:a:h}"

# A few copied functions (e.g. uninstall_oh_my_zsh) mention $ZSH; point it here.
ZSH="$ZSH_CONFIG_DIR"

# Cache for completion dumps and feature probes, kept out of the repo.
ZSH_CACHE_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/zsh-config"
[[ -d "$ZSH_CACHE_DIR/completions" ]] || mkdir -p "$ZSH_CACHE_DIR/completions"
(( ${fpath[(Ie)$ZSH_CACHE_DIR/completions]} )) || fpath=("$ZSH_CACHE_DIR/completions" $fpath)

# Completion system. -i skips insecure directories instead of prompting.
autoload -Uz compinit
compinit -i -d "$ZSH_CACHE_DIR/zcompdump-${ZSH_VERSION}"

# Library files, in the same alphabetical order Oh My Zsh uses
# (functions.zsh must load before misc.zsh and termsupport.zsh).
for _zc_file in "$ZSH_CONFIG_DIR"/lib/*.zsh(N); do
  source "$_zc_file"
done
unset _zc_file

# Prompt: ➜ folder git:(branch) ✗
source "$ZSH_CONFIG_DIR/themes/robbyrussell.zsh-theme"

# Completion colors match `ls`, as Oh My Zsh does after loading the theme.
[[ -z "$LS_COLORS" ]] || zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
