#!/bin/bash
set -e
mkdir -p ~/.config/nvim ~/.config/mise ~/.claude ~/.codex ~/.gemini/antigravity-cli ~/.gemini/config ~/.local/bin
ln -sf ~/dotfiles/.bashrc ~/.bashrc
ln -sf ~/dotfiles/.zshrc ~/.zshrc
ln -sf ~/dotfiles/.profile ~/.profile
ln -sf ~/dotfiles/.bash_profile ~/.bash_profile
ln -sf ~/dotfiles/.zprofile ~/.zprofile
ln -sf ~/dotfiles/.bash_aliases ~/.bash_aliases
ln -sf ~/dotfiles/.tmux.conf ~/.tmux.conf
ln -sf ~/dotfiles/.flake8 ~/.flake8
ln -sf ~/dotfiles/.config/nvim/init.vim ~/.config/nvim/init.vim
ln -sf ~/dotfiles/.config/nvim/coc-settings.json ~/.config/nvim/coc-settings.json
ln -sf ~/dotfiles/.config/mise/config.toml ~/.config/mise/config.toml
excludes="$(git config --global --get core.excludesfile || true)"
if [ -z "$excludes" ] || [ "$excludes" = '~/dotfiles/.config/git/ignore' ] || [ "$excludes" = "$HOME/dotfiles/.config/git/ignore" ]; then
  git config --global core.excludesfile '~/dotfiles/.config/git/ignore'
else
  echo "core.excludesfile は $excludes に設定済みのため変更しない。ルールを ~/dotfiles/.config/git/ignore へ取り込んでから設定を外し、再実行する。" >&2
fi
ln -sf ~/dotfiles/.default-python-packages ~/.default-python-packages
ln -sf ~/dotfiles/.default-npm-packages ~/.default-npm-packages
ln -sf ~/dotfiles/.editorconfig ~/.editorconfig
ln -sf ~/dotfiles/.git-prompt.sh ~/.git-prompt.sh
ln -sf ~/dotfiles/.claude/managed-settings.json ~/.claude/managed-settings.json
# ~/.claude/settings.json は Claude Code が書き換えるローカルのファイルにし、claude-* が起動時に
# managed-settings.json をマージする。jq がまだない環境でも動くよう、ここでは jq を使わない。
# シンボリックリンクは、リンク先の内容（リンク切れなら managed-settings.json）を一時ファイルに写してから置き換える。
# リンク先が読めないときや、権限のないディレクトリに隠れてあるかどうか分からないときは、置き換えない。
# 多段のリンク切れは、途中のリンクをたどって判定する（循環に備えて 40 段まで）。
link_target_missing() {
  local d p n="${2:-0}"
  ((n < 40)) || return 1
  d="$(readlink "$1")" || return 1
  [[ "$d" == /* ]] || d="$(dirname "$1")/$d"
  # A trailing slash would make -L look through the link, so drop it.
  while [[ "$d" != / && "$d" == */ ]]; do
    d="${d%/}"
  done
  while p="$(dirname "$d")"; [[ "$p" != "$d" ]]; do
    if [[ -d "$p" && -x "$p" ]]; then
      [[ -e "$d" ]] && return 1
      if [[ -L "$d" ]]; then
        link_target_missing "$d" $((n + 1))
        return
      fi
      return 0
    fi
    if [[ -L "$p" && ! -e "$p" ]]; then
      link_target_missing "$p" $((n + 1))
      return
    fi
    [[ -e "$p" ]] && return 1
    d="$p"
  done
  return 1
}
if [ -L ~/.claude/settings.json ] && { { [ -e ~/.claude/settings.json ] && [ ! -r ~/.claude/settings.json ]; } ||
  { [ ! -e ~/.claude/settings.json ] && ! link_target_missing ~/.claude/settings.json; }; }; then
  echo "~/.claude/settings.json のリンク先を読めないため置き換えない。リンク先の権限を確かめてから再実行する。" >&2
elif [ -L ~/.claude/settings.json ]; then
  src=~/dotfiles/.claude/managed-settings.json
  [ -e ~/.claude/settings.json ] && src=~/.claude/settings.json
  tmp="$(mktemp "$HOME/.claude/settings.json.XXXXXX")"
  trap 'rm -f "$tmp"' EXIT
  cat "$src" >"$tmp"
  chmod 600 "$tmp"
  mv "$tmp" ~/.claude/settings.json
  trap - EXIT
fi
if [ ! -e ~/.claude/settings.json ] && [ ! -L ~/.claude/settings.json ]; then
  install -m 600 ~/dotfiles/.claude/managed-settings.json ~/.claude/settings.json
fi
ln -sf ~/dotfiles/.claude/settings-aws.json ~/.claude/settings-aws.json
ln -sf ~/dotfiles/.claude/settings-gh.json ~/.claude/settings-gh.json
ln -sf ~/dotfiles/.claude/CLAUDE.md ~/.claude/CLAUDE.md
ln -sf ~/dotfiles/.local/bin/claude-safe ~/.local/bin/claude-safe
ln -sf ~/dotfiles/.local/bin/claude-aws ~/.local/bin/claude-aws
ln -sf ~/dotfiles/.local/bin/claude-gh ~/.local/bin/claude-gh
ln -sf ~/dotfiles/.codex/AGENTS.md ~/.codex/AGENTS.md
ln -sf ~/dotfiles/.codex/aws.config.toml ~/.codex/aws.config.toml
ln -sf ~/dotfiles/.codex/gh.config.toml ~/.codex/gh.config.toml
ln -sf ~/dotfiles/.local/bin/codex-aws ~/.local/bin/codex-aws
ln -sf ~/dotfiles/.local/bin/codex-gh ~/.local/bin/codex-gh
ln -sf ~/dotfiles/.gemini/antigravity-cli/managed-settings.json ~/.gemini/antigravity-cli/managed-settings.json
ln -sf ~/dotfiles/.gemini/antigravity-cli/settings-aws.json ~/.gemini/antigravity-cli/settings-aws.json
ln -sf ~/dotfiles/.gemini/antigravity-cli/settings-gh.json ~/.gemini/antigravity-cli/settings-gh.json
ln -sf ~/dotfiles/.gemini/config/AGENTS.md ~/.gemini/config/AGENTS.md
ln -sf ~/dotfiles/.gemini/config/mcp_config.json ~/.gemini/config/mcp_config.json
ln -sf ~/dotfiles/.local/bin/agy-safe ~/.local/bin/agy-safe
ln -sf ~/dotfiles/.local/bin/agy-aws ~/.local/bin/agy-aws
ln -sf ~/dotfiles/.local/bin/agy-gh ~/.local/bin/agy-gh
