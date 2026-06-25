# ~/.bashrc — dev sandbox
# ============================================================================

# If not running interactively, don't do anything
[[ $- != *i* ]] && return

# ── bash_completion ──────────────────────────────────────────────────────────
if [ -f /usr/share/bash-completion/bash_completion ]; then
    source /usr/share/bash-completion/bash_completion
fi

# ── Editor ──────────────────────────────────────────────────────────────────
export EDITOR=vim
export VISUAL=vim

# ── Local bin ────────────────────────────────────────────────────────────────
export PATH="$HOME/.local/bin:$PATH"

# ── bashrc.d — load modular config ──────────────────────────────────────────
if [ -d "${HOME}/.bashrc.d" ]; then
    for f in "${HOME}"/.bashrc.d/*.sh; do
        [ -f "$f" ] && source "$f"
    done
    unset f
fi
