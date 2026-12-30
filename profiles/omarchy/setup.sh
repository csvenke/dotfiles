#!/usr/bin/env bash

set -euo pipefail

PROFILE_PATH="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
STATE_PATH="${XDG_STATE_HOME:-$HOME/.local/state}/dotfiles"

if ! pacman -Q keyd &>/dev/null; then
  echo "omarchy: installing keyd"
  sudo pacman -S --needed --noconfirm keyd
fi

keyd_changed=false
if ! cmp -s "$PROFILE_PATH/etc/keyd/default.conf" /etc/keyd/default.conf; then
  echo "omarchy: installing /etc/keyd/default.conf"
  sudo install -Dm644 "$PROFILE_PATH/etc/keyd/default.conf" /etc/keyd/default.conf
  keyd_changed=true
fi

if ! systemctl is-enabled --quiet keyd; then
  echo "omarchy: enabling keyd"
  sudo systemctl enable --now keyd
elif [ "$keyd_changed" = true ]; then
  sudo keyd reload
fi

if command -v superwhisper &>/dev/null; then
  superwhisper shortcuts set hold "RightSuper"
fi

mise_marker="$STATE_PATH/omarchy-mise-cleaned"
if [ ! -e "$mise_marker" ] && command -v omarchy-mise-default-tools &>/dev/null; then
  echo "omarchy: disabling default mise tools"
  omarchy-mise-default-tools disable
  rm -rf "$HOME/.local/share/mise/installs" "$HOME/.cache/mise"
  mkdir -p "$STATE_PATH"
  touch "$mise_marker"
fi
