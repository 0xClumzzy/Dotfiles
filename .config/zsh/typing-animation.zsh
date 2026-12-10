#!/usr/bin/env zsh
# typing-animation.zsh - animated effects on text as you type in zsh.
#
# Styles (typing-animation style <name>):
#   glow    - typed chars glow in an accent color and fade to normal
#   rainbow - flowing rainbow trail behind the cursor
#   fire    - white-hot sparks cooling through yellow/orange to red
#   glitch  - newest chars flicker with random styles for a split second
#   wave    - a rainbow wave rolls across the whole line while you type
#
# Usage:
#   source ~/.config/zsh/typing-animation.zsh
#   typing-animation style wave
#   typing-animation list
#   typing-animation off|on
#
# Tweak: _TYPING_ANIM_ACCENT, _TYPING_ANIM_TARGET, _TYPING_ANIM_DURATION,
#        _TYPING_ANIM_WAVE_DURATION, _TYPING_ANIM_TICK, _TYPING_ANIM_STYLE.

zmodload zsh/datetime

typeset -g  _TYPING_ANIM_ENABLED=${_TYPING_ANIM_ENABLED:-1}
typeset -g  _TYPING_ANIM_STYLE=${_TYPING_ANIM_STYLE:-glow}
typeset -g  _TYPING_ANIM_ACCENT=${_TYPING_ANIM_ACCENT:-#ffffff}
typeset -g  _TYPING_ANIM_TARGET=${_TYPING_ANIM_TARGET:-#d8d8d8}
typeset -gF _TYPING_ANIM_DURATION=${_TYPING_ANIM_DURATION:-0.18}
typeset -gF _TYPING_ANIM_WAVE_DURATION=${_TYPING_ANIM_WAVE_DURATION:-0.6}
typeset -gF _TYPING_ANIM_TICK=${_TYPING_ANIM_TICK:-0.02}
typeset -gF _TYPING_ANIM_LAST=0
typeset -gi _TYPING_ANIM_FD=0
typeset -gi _TYPING_ANIM_ADDED=0
typeset -ga _TYPING_ANIM_TRAIL=()
typeset -ga _TYPING_ANIM_FRAMES=()
typeset -ga _TYPING_ANIM_RAINBOW=()
typeset -ga _TYPING_ANIM_FIRE=()
typeset -ga _TYPING_ANIM_GLITCH=(
    'fg=#ff5f5f,bold' 'standout' 'fg=#5fff5f,underline'
    'fg=#5f5fff,bold,underline' 'fg=#ff5fff,standout' 'fg=#ffff5f'
)

# Zero-width marker appended after our specs so we can tell (on the next
# redraw) whether region_highlight still contains our entries or was reset
# by another hook such as zsh-syntax-highlighting.
typeset -g _TYPING_ANIM_SENTINEL='0 0 fg=#010203'

# hsv (h 0-359, s/v 0-100) -> REPLY as #rrggbb
_typing_anim_hsv_hex() {
    local -i h=$1 s=$2 v=$3
    local -i vv=$(( v * 255 / 100 ))
    local -i c=$(( vv * s / 100 ))
    local -i rmod=$(( h % 120 ))
    local -i x=$(( c * ( rmod < 60 ? rmod : 120 - rmod ) / 60 ))
    local -i m=$(( vv - c ))
    local -i r g b
    case $(( h / 60 )) in
        0) r=$c g=$x b=0 ;;
        1) r=$x g=$c b=0 ;;
        2) r=0 g=$c b=$x ;;
        3) r=0 g=$x b=$c ;;
        4) r=$x g=0 b=$c ;;
        *) r=$c g=0 b=$x ;;
    esac
    REPLY="$(printf '#%02x%02x%02x' $(( r + m )) $(( g + m )) $(( b + m )))"
}

# Blend two hex colors, t = 0..10 -> REPLY as #rrggbb
_typing_anim_lerp_hex() {
    local from=${1#\#} to=${2#\#}
    local -i t=$3
    local rr gg bb
    local -i fr fgc fb tr tg tb
    rr=${from[1,2]}; gg=${from[3,4]}; bb=${from[5,6]}
    fr=$(( 16#$rr )); fgc=$(( 16#$gg )); fb=$(( 16#$bb ))
    rr=${to[1,2]}; gg=${to[3,4]}; bb=${to[5,6]}
    tr=$(( 16#$rr )); tg=$(( 16#$gg )); tb=$(( 16#$bb ))
    REPLY="$(printf '#%02x%02x%02x' \
        $(( fr + (tr - fr) * t / 10 )) \
        $(( fgc + (tg - fgc) * t / 10 )) \
        $(( fb + (tb - fb) * t / 10 )))"
}

# Precompute palettes once at load time.
_typing_anim_build_palettes() {
    local -i i
    _TYPING_ANIM_FRAMES=()
    for (( i = 1; i <= 10; i++ )); do
        _typing_anim_lerp_hex $_TYPING_ANIM_ACCENT $_TYPING_ANIM_TARGET $i
        _TYPING_ANIM_FRAMES+=("$REPLY")
    done
    _TYPING_ANIM_RAINBOW=()
    for (( i = 0; i < 24; i++ )); do
        _typing_anim_hsv_hex $(( i * 15 )) 80 100
        _TYPING_ANIM_RAINBOW+=("$REPLY")
    done
    _TYPING_ANIM_FIRE=()
    for (( i = 0; i < 10; i++ )); do
        _typing_anim_hsv_hex $(( 60 - i * 6 )) $(( i * 11 )) 100
        _TYPING_ANIM_FIRE+=("$REPLY")
    done
}
_typing_anim_build_palettes

# How long the effect stays alive after the last keystroke.
_typing_anim_max_age() {
    case $_TYPING_ANIM_STYLE in
        wave) REPLY=$_TYPING_ANIM_WAVE_DURATION ;;
        *)    REPLY=$_TYPING_ANIM_DURATION ;;
    esac
}

# One timer tick: unregister, close fd, redraw while the effect is still hot.
_typing_anim_tick() {
    local fd=$1
    zle -F $fd 2>/dev/null
    exec {fd}<&-
    _TYPING_ANIM_FD=0
    _typing_anim_max_age
    if (( EPOCHREALTIME - _TYPING_ANIM_LAST < REPLY )); then
        zle -R
        _typing_anim_start_timer
    fi
}

# Arm a single-shot timer (zle -F fires when the sleep's fd becomes readable).
_typing_anim_start_timer() {
    (( _TYPING_ANIM_FD )) && return
    local fd
    exec {fd}< <(sleep $_TYPING_ANIM_TICK)
    zle -F $fd _typing_anim_tick
    _TYPING_ANIM_FD=$fd
}

# Per-character trail: glow / rainbow / fire / glitch.
_typing_anim_paint_trail() {
    local -F now=$1
    local -F age
    local entry
    local -F ts
    local style
    local -i pos f idx frame=$(( now * 12 ))
    local -a keep
    for entry in $_TYPING_ANIM_TRAIL; do
        pos=${entry%%:*}
        ts=${entry##*:}
        age=$(( now - ts ))
        (( age < _TYPING_ANIM_DURATION )) || continue
        keep+=("$entry")
        f=$(( age * 10 / _TYPING_ANIM_DURATION ))
        (( f > 9 )) && f=9
        (( f < 0 )) && f=0
        style=''
        case $_TYPING_ANIM_STYLE in
            fire)
                idx=$(( f * 9 / 10 + 1 ))
                style="fg=${_TYPING_ANIM_FIRE[idx]}"
                ;;
            rainbow)
                idx=$(( ( pos * 2 + frame ) % 24 + 1 ))
                _typing_anim_lerp_hex ${_TYPING_ANIM_RAINBOW[idx]} \
                    $_TYPING_ANIM_TARGET $(( f > 4 ? ( f - 4 ) * 2 : 0 ))
                style="fg=$REPLY"
                ;;
            glitch)
                if (( age < 0.08 )); then
                    style=${_TYPING_ANIM_GLITCH[RANDOM % ${#_TYPING_ANIM_GLITCH} + 1]}
                fi
                ;;
            *)
                style="fg=${_TYPING_ANIM_FRAMES[f+1]}"
                ;;
        esac
        if [[ -n $style ]]; then
            region_highlight+=("$pos $(( pos + 1 )) $style")
            (( _TYPING_ANIM_ADDED++ ))
        fi
    done
    _TYPING_ANIM_TRAIL=($keep)
}

# Whole-line rainbow wave that rolls while you type.
_typing_anim_paint_wave() {
    local -F now=$1
    local -F age=$(( now - _TYPING_ANIM_LAST ))
    (( age < _TYPING_ANIM_WAVE_DURATION )) || return
    local -i len=${#BUFFER}
    (( len )) || return
    local -i start=0
    (( len > 200 )) && start=$(( len - 200 ))
    local -i frame=$(( age * 48 ))
    local -i fade=$(( age > _TYPING_ANIM_WAVE_DURATION * 0.7 ?
        ( age - _TYPING_ANIM_WAVE_DURATION * 0.7 ) * 10 / ( _TYPING_ANIM_WAVE_DURATION * 0.3 ) : 0 ))
    (( fade > 10 )) && fade=10
    local -a faded
    local -i i idx
    local color
    if (( fade )); then
        for (( i = 1; i <= 24; i++ )); do
            _typing_anim_lerp_hex ${_TYPING_ANIM_RAINBOW[i]} $_TYPING_ANIM_TARGET $fade
            faded[i]=$REPLY
        done
    fi
    for (( i = start; i < len; i++ )); do
        idx=$(( ( i + frame ) % 24 + 1 ))
        color=${faded[idx]:-${_TYPING_ANIM_RAINBOW[idx]}}
        region_highlight+=("$i $(( i + 1 )) fg=$color")
        (( _TYPING_ANIM_ADDED++ ))
    done
}

# Paint the active effect. Runs after zsh-syntax-highlighting's pre-redraw hook.
_typing_anim_pre_redraw() {
    (( _TYPING_ANIM_ENABLED )) || return
    # Drop the specs we appended last redraw, unless region_highlight was
    # already reset by another hook (then ours are gone too).
    if (( _TYPING_ANIM_ADDED )) &&
       [[ ${region_highlight[-1]:-} == $_TYPING_ANIM_SENTINEL ]]; then
        region_highlight=("${(@)region_highlight[1,$(( ${#region_highlight} - _TYPING_ANIM_ADDED - 1 ))]}")
    fi
    _TYPING_ANIM_ADDED=0
    local -F now=$EPOCHREALTIME
    case $_TYPING_ANIM_STYLE in
        wave) _typing_anim_paint_wave $now ;;
        *)    _typing_anim_paint_trail $now ;;
    esac
    if (( _TYPING_ANIM_ADDED )); then
        region_highlight+=("$_TYPING_ANIM_SENTINEL")
    fi
}

# Wrap self-insert: type the char, record it, keep the timer alive.
_typing_anim_self_insert() {
    zle .self-insert
    (( _TYPING_ANIM_ENABLED )) || return
    _TYPING_ANIM_LAST=$EPOCHREALTIME
    _TYPING_ANIM_TRAIL+=("$(( CURSOR - 1 )):$EPOCHREALTIME")
    _typing_anim_start_timer
}

# Clean up timers and state when the line is accepted.
_typing_anim_line_finish() {
    if (( _TYPING_ANIM_FD )); then
        zle -F $_TYPING_ANIM_FD 2>/dev/null
        exec {_TYPING_ANIM_FD}<&-
        _TYPING_ANIM_FD=0
    fi
    _TYPING_ANIM_TRAIL=()
    _TYPING_ANIM_ADDED=0
}

typing-animation() {
    case $1 in
        on)  _TYPING_ANIM_ENABLED=1 ;;
        off) _TYPING_ANIM_ENABLED=0; _TYPING_ANIM_TRAIL=() ;;
        style)
            case $2 in
                glow|rainbow|fire|glitch|wave) _TYPING_ANIM_STYLE=$2 ;;
                list|'') print 'styles: glow rainbow fire glitch wave' ;;
                *) print -u2 "unknown style: $2"; return 1 ;;
            esac
            ;;
        list) print 'styles: glow rainbow fire glitch wave' ;;
        *) print 'usage: typing-animation on|off|style <name>|list'; return 1 ;;
    esac
}

autoload -Uz add-zle-hook-widget
add-zle-hook-widget line-pre-redraw _typing_anim_pre_redraw
add-zle-hook-widget line-finish      _typing_anim_line_finish
zle -N self-insert _typing_anim_self_insert
