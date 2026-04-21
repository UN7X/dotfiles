# =============================================================================
# 1. PRE-INIT (Must stay at the top)
# =============================================================================
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# =============================================================================
# 2. HISTORY & ENV
# =============================================================================
HISTSIZE=5000
HISTFILE=~/.zsh_history
SAVEHIST=$HISTSIZE
HISTDUP=erase
dwns=~/Downloads
docs=~/Documents
pics=~/Pictures
proj=~/Projects
cpp=~/Projects/playground/cpp
hskl=~/Projects/playground/haskell
java=~/Projects/playground/java
py=~/Projects/playground/python
rs=~/Projects/playground/rust

setopt appendhistory sharehistory hist_ignore_space hist_ignore_all_dups hist_save_no_dups hist_find_no_dups
bindkey -e

eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
[ -f "/home/fox/.ghcup/env" ] && . "/home/fox/.ghcup/env"

# =============================================================================
# 3. ZINIT & PLUGINS
# =============================================================================
if [[ ! -f $HOME/.local/share/zinit/zinit.git/zinit.zsh ]]; then
    print -P "%F{33} %F{220}Installing ZINIT…%f"
    command mkdir -p "$HOME/.local/share/zinit" && command chmod g-rwX "$HOME/.local/share/zinit"
    command git clone https://github.com/zdharma-continuum/zinit "$HOME/.local/share/zinit/zinit.git"
fi
source "$HOME/.local/share/zinit/zinit.git/zinit.zsh"
autoload -Uz _zinit
(( ${+_comps} )) && _comps[zinit]=_zinit

# Annexes
zinit light-mode for \
    zdharma-continuum/zinit-annex-as-monitor \
    zdharma-continuum/zinit-annex-bin-gem-node \
    zdharma-continuum/zinit-annex-patch-dl \
    zdharma-continuum/zinit-annex-rust

# Core Plugins
zinit light zsh-users/zsh-syntax-highlighting
zinit light zsh-users/zsh-completions
zinit light zsh-users/zsh-autosuggestions
zinit ice depth=1; zinit light romkatv/powerlevel10k
zinit light Aloxaf/fzf-tab

# Snippets
zinit snippet OMZL::git.zsh
zinit snippet OMZP::git
zinit snippet OMZP::sudo
zinit snippet OMZP::archlinux
zinit snippet OMZP::command-not-found

# =============================================================================
# 4. COMPLETIONS
# =============================================================================
zstyle :compinstall filename '/home/fox/.zshrc'
autoload -Uz compinit
compinit

# =============================================================================
# 5. ALIASES & FUNCTIONS
# =============================================================================
alias pwr5='poweroff'
alias rst5='reboot'
alias ..='cd ..'
alias ...='cd ..; cd ..'
alias rcat='/usr/bin/cat'
alias stillalive='/home/fox/Applications/net9.0/stillalive '
alias colormap='for i in {0..255}; do print -Pn "%K{$i}  %k%F{$i}${(l:3::0:)i}%f " ${${(M)$((i%6)):#3}:+$'\n'}; done'

cmd() {
  print -l "programs:" "stillalive" "musikcube" "mc" "nano" "settings:" "impala" "bluetuith" "brew" "yay" "pacman" "ncdu"
}

fixbce() {
  sudo rmmod -f apple-bce && sleep 2 && sudo modprobe apple-bce
}

cat() {
  if [ -t 1 ]; then
    command bat --paging=never "$@"
  else
    command /usr/bin/cat "$@"
  fi
}

ls() {
  local max=200
  if (( $# != 1 )) || [[ "$1" == -* ]]; then
    command eza --group-directories-first --icons --grid "$@"
    return
  fi
  local target="$1"
  local count=$(command eza -1a --color=never --icons=never "$target" 2>/dev/null | wc -l | tr -d ' ')
  
  if [[ -n "$count" && "$count" -gt "$max" ]]; then
    command eza -1a --group-directories-first --icons "$target" | head -n "$max"
    print -P "%F{yellow}… truncated: showing ${max}/${count} entries (%$((count-max)) more)%f"
  else
    command eza -1a --group-directories-first --icons "$target"
  fi
}

run() {
    local verbose=0
    local filename=""
    local -a prog_args 

    while [[ $# -gt 0 ]]; do
        case "$1" in
            -v|--verbose) verbose=1; shift ;;
            -h|--help)
                echo "Usage: run [run-opts] <file> [program-opts]"
                return 0 ;;
            *)
                if [[ -z "$filename" && -f "$1" ]]; then filename="$1"
                else prog_args+=("$1") fi
                shift ;;
        esac
    done

    [[ -z "$filename" ]] && { echo "Error: No valid file provided."; return 1; }

    local ext="${filename##*.}"
    [[ $verbose -eq 1 ]] && echo "File: $filename\nExtension: $ext\nArgs: ${prog_args[*]}"

    case "$ext" in
        py) _run_check "python3" "$filename" "${prog_args[@]}" ;;
        js) _run_check "node" "$filename" "${prog_args[@]}" ;;
        cpp|cc)
            if _ensure_cmd "g++"; then
                local tmp_bin="/tmp/zsh_run_cpp_${USER}_${RANDOM}"
                g++ -std=c++17 "$filename" -o "$tmp_bin" && "$tmp_bin" "${prog_args[@]}"; rm -f "$tmp_bin"
            fi ;;
        c)
            if _ensure_cmd "gcc"; then
                local tmp_bin="/tmp/zsh_run_c_${USER}_${RANDOM}"
                gcc "$filename" -o "$tmp_bin" && "$tmp_bin" "${prog_args[@]}"; rm -f "$tmp_bin"
            fi ;;
        java) _ensure_cmd "java" && java "$filename" "${prog_args[@]}" ;;
        rs) 
            if _ensure_cmd "rustc"; then
                 local tmp_bin="/tmp/zsh_run_rs_${USER}_${RANDOM}"
                 rustc "$filename" -o "$tmp_bin" && "$tmp_bin" "${prog_args[@]}"; rm -f "$tmp_bin"
            fi ;;
        sh) _run_check "bash" "$filename" "${prog_args[@]}" ;;
        *) echo "Unknown extension: .$ext"; return 1 ;;
    esac
}

_ensure_cmd() {
    command -v "$1" &> /dev/null || { echo "Error: Command '$1' not found."; return 1; }
}

_run_check() {
    local cmd="$1"; shift
    _ensure_cmd "$cmd" && "$cmd" "$@"
}

# =============================================================================
# 6. EXTERNAL TOOLS INIT 
# =============================================================================
eval "$(fzf --zsh)"
source /home/fox/.config/broot/launcher/bash/br

# Zoxide initialization (Overrides 'cd' directly)
eval "$(zoxide init zsh --cmd cd)"

# =============================================================================
# 7. POST-INIT / AESTHETICS
# =============================================================================
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

echo "\n\n"
fastfetch --pipe false
echo "\n\n"
