#!/usr/bin/env bash
# Core environment variables and exports
# Sourced by both bash and zsh

# XDG Base Directory Specification
export XDG_DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
export XDG_STATE_HOME="${XDG_STATE_HOME:-$HOME/.local/state}"
export XDG_CACHE_HOME="${XDG_CACHE_HOME:-$HOME/.cache}"

# Editor
if command -v nvim >/dev/null 2>&1; then
    export EDITOR="nvim"
    export VISUAL="nvim"
elif command -v vim >/dev/null 2>&1; then
    export EDITOR="vim"
    export VISUAL="vim"
else
    export EDITOR="vi"
    export VISUAL="vi"
fi

# Pager
export PAGER="less"
export LESS="-R -F -X"

# Colors
export CLICOLOR=1
# Colors (soft pastel: lavender dirs, mint executables, peach archives, pink media)
export LS_COLORS='no=00:rs=0:fi=38;5;252:di=1;38;5;146:ln=38;5;116:pi=38;5;110:so=38;5;110:do=38;5;216:bd=38;5;216:cd=38;5;216:or=38;5;174:ex=1;38;5;121:*.tar=38;5;216:*.tgz=38;5;216:*.zip=38;5;216:*.gz=38;5;216:*.bz2=38;5;216:*.xz=38;5;216:*.zst=38;5;216:*.7z=38;5;216:*.rar=38;5;216:*.deb=38;5;216:*.rpm=38;5;216:*.jar=38;5;216:*.jpg=38;5;218:*.jpeg=38;5;218:*.png=38;5;218:*.gif=38;5;218:*.bmp=38;5;218:*.svg=38;5;218:*.webp=38;5;218:*.tif=38;5;218:*.tiff=38;5;218:*.xpm=38;5;218:*.mp4=38;5;182:*.mkv=38;5;182:*.mov=38;5;182:*.avi=38;5;182:*.webm=38;5;182:*.mpg=38;5;182:*.mpeg=38;5;182:*.mp3=38;5;141:*.ogg=38;5;141:*.wav=38;5;141:*.flac=38;5;141:*.m4a=38;5;141:*.pdf=38;5;223:*.doc=38;5;223:*.docx=38;5;223:*.odt=38;5;223'
export EZA_COLORS='di=1;38;5;146:ex=1;38;5;121:fi=38;5;252:ln=38;5;116:or=38;5;174:pi=38;5;110:so=38;5;110:bd=38;5;216:cd=38;5;216:im=38;5;218:vi=38;5;182:mu=38;5;141:lo=38;5;141:cr=38;5;223:do=38;5;223:co=38;5;216:tm=38;5;244:da=38;5;244:in=38;5;244:sn=38;5;244:sb=38;5;244:uu=38;5;116:gu=38;5;116:hd=1;38;5;146:xx=38;5;245:lp=38;5;116:cc=38;5;174:mp=1;38;5;146:*.tar=38;5;216:*.tgz=38;5;216:*.zip=38;5;216:*.gz=38;5;216:*.bz2=38;5;216:*.xz=38;5;216:*.zst=38;5;216:*.7z=38;5;216:*.rar=38;5;216:*.deb=38;5;216:*.rpm=38;5;216:*.jar=38;5;216:*.jpg=38;5;218:*.jpeg=38;5;218:*.png=38;5;218:*.gif=38;5;218:*.bmp=38;5;218:*.svg=38;5;218:*.webp=38;5;218:*.tif=38;5;218:*.tiff=38;5;218:*.xpm=38;5;218:*.mp4=38;5;182:*.mkv=38;5;182:*.mov=38;5;182:*.avi=38;5;182:*.webm=38;5;182:*.mpg=38;5;182:*.mpeg=38;5;182:*.mp3=38;5;141:*.ogg=38;5;141:*.wav=38;5;141:*.flac=38;5;141:*.m4a=38;5;141:*.pdf=38;5;223:*.doc=38;5;223:*.docx=38;5;223:*.odt=38;5;223'

# Man page colors
export LESS_TERMCAP_mb=$'\E[01;31m'
export LESS_TERMCAP_md=$'\E[01;31m'
export LESS_TERMCAP_me=$'\E[0m'
export LESS_TERMCAP_se=$'\E[0m'
export LESS_TERMCAP_so=$'\E[01;44;33m'
export LESS_TERMCAP_ue=$'\E[0m'
export LESS_TERMCAP_us=$'\E[01;32m'

# Locale
export LANG="${LANG:-en_US.UTF-8}"
export LC_ALL="${LC_ALL:-en_US.UTF-8}"

# Tool-specific
export LINUXTOOLBOXDIR="$HOME/linuxtoolbox"
export SKELETONKEY_PATH="$HOME/.SkeletonKey"
export PNPM_HOME="$HOME/.local/share/pnpm"

# Security/CTF tools paths
export PATH="$HOME/scripts/BASH:$PATH"
export PATH="$HOME/.mimicode/bin:$PATH"
export PATH="$HOME/.opencode/bin:$PATH"

# Disable bell for interactive shells
if [[ $- == *i* ]]; then
    if [ -n "$BASH_VERSION" ]; then
        bind "set bell-style none" 2>/dev/null
        bind "set completion-ignore-case on" 2>/dev/null
        bind "set show-all-if-ambiguous On" 2>/dev/null
    fi
    stty -ixon 2>/dev/null  # Ctrl-S for history navigation
fi