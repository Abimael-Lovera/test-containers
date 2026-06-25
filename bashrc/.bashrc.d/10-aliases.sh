# ── File navigation ─────────────────────────────────────────────────────────
alias ll='ls -lah'
alias la='ls -A'
alias l='ls -F'
alias ..='cd ..'
alias ...='cd ../..'

# ── Git shortcuts ───────────────────────────────────────────────────────────
alias g='git'
alias gst='git status'
alias gd='git diff'
alias gl='git log --oneline --graph --decorate'
alias gp='git push'
alias gc='git commit'
alias gca='git commit --amend'
alias gco='git checkout'
alias gb='git branch'
alias gsv='git stash list'
alias gr='git remote -v'

# ── Safety nets ─────────────────────────────────────────────────────────────
alias rm='rm -i'
alias cp='cp -i'
alias mv='mv -i'

# ── Misc ────────────────────────────────────────────────────────────────────
alias path='echo -e "${PATH//:/\\n}"'
alias ports='ss -tulanp'
