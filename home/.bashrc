# If not running interactively, don't do anything
[[ $- != *i* ]] && return

_source_if_exists() {
  if test -r "$1"; then
    source "$1"
  fi
}

_has_cmd() {
  command -v "$1" &>/dev/null
}

_detect_system() {
  if [ -f /etc/os-release ]; then
    (source /etc/os-release && echo "$ID $ID_LIKE")
  else
    uname | tr "[:upper:]" "[:lower:]"
  fi
}

_update_system() {
  case " $(_detect_system) " in
  *" arch "*)
    sudo pacman -Syu
    ;;
  *" ubuntu "* | *" debian "*)
    sudo apt update && sudo apt upgrade
    ;;
  *" darwin "*)
    brew update && brew upgrade
    ;;
  *)
    echo "system not supported"
    ;;
  esac
}

_git_main_branch() {
  git rev-parse --abbrev-ref refs/remotes/origin/HEAD | sed 's|^origin/||'
}

_git_worktree_base_path() {
  dirname "$(git rev-parse --path-format=absolute --git-common-dir)"
}

_git_worktree_base_name() {
  basename "$(_git_worktree_base_path)"
}

_git_all_branches() {
  git fetch origin
  git for-each-ref --format='%(refname:short)' refs/heads/ refs/remotes/ | sed "s@origin/@@" | grep -v "^origin"
}

_git_find_branch() {
  _git_all_branches | fzf | _clipboard_copy
}

_git_push_current_branch() {
  local current_branch
  current_branch="$(git branch --show-current)"

  if [ -z "$current_branch" ]; then
    echo "Error: Could not find current branch!"
    return
  fi

  git push origin "${current_branch}" "$@"
}

_git_push_force_current_branch() {
  _git_push_current_branch --force-with-lease "$@"
}

_git_sync_current_branch() {
  git fetch origin

  local current_branch
  current_branch="$(git branch --show-current)"

  if [ -z "$current_branch" ]; then
    echo "Error: Could not find current branch!"
    return
  fi

  git rebase origin/"${current_branch}" "$@"
}

_git_switch_main_branch() {
  git fetch origin
  git switch "$(_git_main_branch)"
}

_git_rebase_branch() {
  git fetch origin
  git rebase -i "$(git merge-base HEAD "origin/$(_git_main_branch)")"
}

_git_add_all() {
  git add . && git status -s
}

_git_unstage_all() {
  git restore --staged . && git status -s
}

_git_find_commit() {
  git log --oneline --color=always | fzf --ansi --preview 'git show --color=always --no-patch {1}'
}

_git_switch_local_branch() {
  local branch_name="$1"

  if [ -z "$branch_name" ]; then
    return 1
  fi

  git fetch origin
  git switch --create "$branch_name"
}

_git_switch_remote_branch() {
  local branch_name="$1"

  if [ -z "$branch_name" ]; then
    return 1
  fi

  git fetch origin
  git switch "$branch_name"
}

_eza_list_files() {
  command eza --icons --colour=auto --sort=type --group-directories-first "$@"
}

_clipboard_copy() {
  if [ -n "$WAYLAND_DISPLAY" ] && _has_cmd "wl-copy"; then
    wl-copy
  elif _has_cmd "xclip"; then
    xclip -selection clipboard
  elif _has_cmd "pbcopy"; then
    pbcopy
  else
    echo "clipboard: no copy command found" >&2
    return 1
  fi
}

_mempalace-init() {
  local path
  path="$(pwd)"

  local wing
  wing="$(_git_worktree_base_name)"

  mempalace init --yes --no-llm "$path" </dev/null || return 1

  if [ -f .gitignore ]; then
    git checkout -- .gitignore 2>/dev/null || true
  fi

  mempalace mine "$path" --wing "$wing" || return 1
  mempalace compress --wing "$wing" || return 1
}

_bat_cat() {
  bat --style=plain "$@"
}

_is_wsl() {
  uname -r | grep -qi microsoft
}

_reload_configs() {
  _source_if_exists "$HOME/.bashrc"

  if [ -n "$TMUX" ] && test -r "$HOME/.config/tmux/tmux.conf"; then
    tmux source "$HOME/.config/tmux/tmux.conf"
  fi
}

_dotfiles_cd() {
  if [ -z "$DOTFILES_PATH" ]; then
    echo "dotfiles: path not set"
    return 1
  fi

  cd "$DOTFILES_PATH" || return
}

_dotfiles_update() {
  if [ -z "$DOTFILES_PATH" ]; then
    echo "dotfiles: path not set"
    return 1
  fi

  nix run "$DOTFILES_PATH#bootstrap"
}

export XDG_CONFIG_HOME="$HOME/.config"
export BASH_SILENCE_DEPRECATION_WARNING=1
export COLORTERM=truecolor

alias which="command -v"
alias update-system="_update_system"
alias src="_reload_configs"

for data_dir in ${XDG_DATA_DIRS//:/ }; do
  if test -r "$data_dir/bash-completion/bash_completion"; then
    source "$data_dir/bash-completion/bash_completion"
    break
  fi
done

if [ -d "$HOME/.config/dotfiles" ]; then
  export DOTFILES_PATH="$HOME/.config/dotfiles"

  alias dot="_dotfiles_cd"
  alias update-dotfiles="_dotfiles_update"
fi

if _has_cmd "nix"; then
  alias devkit-init="nix flake init -t github:csvenke/devkit"
fi

if _has_cmd "git"; then
  alias gd="git diff --staged"
  alias gfb='_git_find_branch'
  alias gfc='_git_find_commit'
  alias gcm='_git_switch_main_branch'
  alias gcb='_git_switch_local_branch'
  alias gcB='_git_switch_remote_branch'
  alias gca='git commit --amend'
  alias gcA='git commit --amend --no-edit'
  alias gaa='_git_add_all'
  alias gua='_git_unstage_all'
  alias gpb='_git_push_current_branch'
  alias gpB='_git_push_force_current_branch'
  alias gs="git status"
  alias gsb='_git_sync_current_branch'
  alias grb='_git_rebase_branch'
fi

if _has_cmd "lazygit"; then
  alias lg='lazygit'
fi

if _has_cmd "eza"; then
  alias ls='_eza_list_files'
  alias la='ls -a'
  alias ll='ls -al'
  alias tree='eza --tree'
fi

if _has_cmd "fuser"; then
  alias killport='fuser -k -n tcp'
fi

alias copy='_clipboard_copy'

if _has_cmd "bat"; then
  alias cat='_bat_cat'
fi

if _has_cmd "nvim"; then
  export EDITOR="nvim"
  export VISUAL="nvim"

  alias vi="nvim --clean"
  alias vim="nvim --clean"
fi

if _has_cmd "direnv"; then
  export DIRENV_WARN_TIMEOUT=1m

  eval "$(direnv hook bash)"
fi

if _has_cmd "mise"; then
  eval "$(mise activate bash)"
fi

if _has_cmd "starship"; then
  eval "$(starship init bash)"
fi

if _has_cmd "fzf"; then
  if _has_cmd "fd"; then
    export FZF_DEFAULT_COMMAND='fd --type file'
    export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
  fi
  export FZF_DEFAULT_OPTS='--style minimal --ansi --layout=reverse --info=inline --border'

  eval "$(fzf --bash)"
fi

if _is_wsl; then
  export BROWSER="/mnt/c/Windows/System32/rundll32.exe url.dll,FileProtocolHandler"
  alias explorer='/mnt/c/Windows/explorer.exe'
  alias start='explorer'
  alias open='explorer'
fi

if _has_cmd "tmux"; then
  alias t='[ -n "$TMUX" ] || tmux new -A -s default'
  alias z='[ -n "$TMUX" ] || tmux new -A -s default'

  if [ -n "$TMUX" ]; then
    for _pc_i in "${!PROMPT_COMMAND[@]}"; do
      [[ ${PROMPT_COMMAND[_pc_i]} == *'\033]0;'* ]] && unset -v "PROMPT_COMMAND[_pc_i]"
    done
    unset _pc_i
    PROMPT_COMMAND+=('printf "\033]0;terminal\007"')
  fi
fi

if _has_cmd "dev"; then
  alias d='dev'
  alias dd='dev'
  alias dc='cd $(dev -p)'
fi

if _has_cmd "sap"; then
  eval "$(sap shell-init bash --aliases)"
fi

if _has_cmd "opencode"; then
  alias oc='opencode'
fi

if _has_cmd "mempalace"; then
  alias mem-init='_mempalace-init'
fi

_source_if_exists "$HOME/.machine/.bashrc"
