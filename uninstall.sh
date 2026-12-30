#!/bin/zsh

set -e

config="${ZDOTDIR:-$HOME}/.zshrc"
begin='# BEGIN GREEN GIT PROMPT'
end='# END GREEN GIT PROMPT'

if [[ ! -f "$config" ]] || ! grep -Fxq "$begin" "$config"; then
  echo "Green Git Prompt is not installed."
  exit 0
fi

backup=$(mktemp "${config}.backup-$(date +%Y%m%d-%H%M%S).XXXXXX")
cp -p "$config" "$backup"

temp=$(mktemp "${config}.XXXXXX")
trap 'rm -f "$temp"' EXIT

awk -v begin="$begin" -v end="$end" '
  $0 == begin {
    if (skip) exit 1
    skip=1
    next
  }
  $0 == end {
    if (!skip) exit 1
    skip=0
    next
  }
  !skip { print }
  END { if (skip) exit 1 }
' "$config" > "$temp"

zsh -n "$temp"
cat "$temp" > "$config"

echo "Green Git Prompt removed successfully."
echo "Backup: $backup"
echo "Restart Terminal or run: exec zsh -l"
