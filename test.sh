#!/bin/zsh

set -eu

project="${0:A:h}"
sandbox=$(mktemp -d)
trap 'rm -rf "$sandbox"' EXIT

export HOME="$sandbox/home"
export ZDOTDIR="$sandbox/config"

mkdir -p "$HOME/Desktop" "$ZDOTDIR" "$sandbox/outside"

config="$ZDOTDIR/.zshrc"
printf '# Existing user configuration\n' > "$config"
cp "$config" "$sandbox/original"

passed=0

function pass() {
  passed=$((passed + 1))
  echo "PASS: $1"
}

function assert_equal() {
  if [[ "$1" != "$2" ]]; then
    echo "FAIL: $3"
    echo "Expected: $2"
    echo "Actual:   $1"
    exit 1
  fi
  pass "$3"
}

function read_prompt() {
  zsh -fic '
    source "$ZDOTDIR/.zshrc"
    cd "$1"
    _green_git_prompt
    print -r -- "$PROMPT"
  ' zsh "$1"
}

zsh -n "$project/install.sh"
zsh -n "$project/uninstall.sh"
pass "Script syntax"

"$project/install.sh" >/dev/null
pass "First installation"

grep -Fxq '# Existing user configuration' "$config"
pass "Existing configuration preserved"

cp "$config" "$sandbox/installed"

"$project/install.sh" >/dev/null
cmp "$config" "$sandbox/installed"
pass "Reinstallation is identical"

assert_equal "$(grep -c '^# BEGIN GREEN GIT PROMPT$' "$config")" \
  "1" "No duplicate configuration"

backups=("$config".backup-*(N))
assert_equal "${#backups}" "2" "Unique installation backups"

assert_equal "$(read_prompt "$HOME")" \
  "/ > " "Home directory"

assert_equal "$(read_prompt "$HOME/Desktop")" \
  "/Desktop > " "Home-relative directory"

assert_equal "$(read_prompt "$sandbox/outside")" \
  "$sandbox/outside > " "Directory outside home"

repo="$HOME/Desktop/test-project"
git init -q -b main "$repo"

assert_equal "$(read_prompt "$repo")" \
  "/Desktop/test-project %F{green}(main)%f > " \
  "Git branch formatting"

git -C "$repo" checkout -qb feature/test

assert_equal "$(read_prompt "$repo")" \
  "/Desktop/test-project %F{green}(feature/test)%f > " \
  "Feature branch formatting"

git -C "$repo" -c user.name=Test \
  -c user.email=test@example.invalid \
  commit --allow-empty -qm "Test commit"

git -C "$repo" checkout -q --detach HEAD
hash=$(git -C "$repo" rev-parse --short HEAD)

assert_equal "$(read_prompt "$repo")" \
  "/Desktop/test-project %F{green}($hash)%f > " \
  "Detached HEAD formatting"

mkdir -p "$HOME/Desktop/100%"

assert_equal "$(read_prompt "$HOME/Desktop/100%")" \
  "/Desktop/100%% > " "Percent character escaping"

"$project/uninstall.sh" >/dev/null
cmp "$config" "$sandbox/original"
pass "Original configuration restored"

"$project/uninstall.sh" >/dev/null
cmp "$config" "$sandbox/original"
pass "Repeated uninstallation"

echo ""
echo "===== TEST SUMMARY ====="
echo "$passed tests passed."
