#!/bin/zsh

set -e

config="${ZDOTDIR:-$HOME}/.zshrc"
begin='# BEGIN GREEN GIT PROMPT'
end='# END GREEN GIT PROMPT'

if ! command -v git >/dev/null 2>&1; then
  echo "Git is required. On macOS, run: xcode-select --install"
  exit 1
fi

touch "$config"
backup=$(mktemp "${config}.backup-$(date +%Y%m%d-%H%M%S).XXXXXX")
cp -p "$config" "$backup"

temp=$(mktemp "${config}.XXXXXX")
trap 'rm -f "$temp"' EXIT

awk -v begin="$begin" -v end="$end" '
  $0 == begin { skip=1; next }
  $0 == end   { skip=0; next }
  !skip       { print }
  END         { if (skip) exit 1 }
' "$config" > "$temp"

cat >> "$temp" <<'PROMPT'
# BEGIN GREEN GIT PROMPT
autoload -Uz add-zsh-hook

function _green_git_prompt() {
  local branch display_path

  display_path="$PWD"

  if [[ "$PWD" == "$HOME" ]]; then
    display_path="/"
  elif [[ "$PWD" == "$HOME/"* ]]; then
    display_path="${PWD#$HOME}"
  fi

  branch=$(git symbolic-ref --quiet --short HEAD 2>/dev/null \
    || git rev-parse --short HEAD 2>/dev/null)

  if [[ -n "$branch" ]]; then
    PROMPT="${display_path//\%/%%} %F{green}(${branch//\%/%%})%f > "
  else
    PROMPT="${display_path//\%/%%} > "
  fi
}

add-zsh-hook precmd _green_git_prompt
_green_git_prompt
# END GREEN GIT PROMPT
PROMPT

zsh -n "$temp"
cat "$temp" > "$config"

echo "Green Git Prompt installed successfully."
echo "Backup: $backup"
echo "Restart Terminal or run: exec zsh -l"
