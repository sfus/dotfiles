#!/bin/sh

# get script located dir
DIR=$(cd $(dirname $0);pwd)

set -e
set -x

# zsh
install -d ~/.zsh
ln -sf $DIR/shell/.zshrc ~/.zshrc
ln -sf $DIR/shell/.zshrc-peco ~/.zshrc-peco
ln -sf $DIR/shell/.zshrc-fzf ~/.zshrc-fzf

# zsh completions (fpath includes ~/.zsh/completions)
install -d ~/.zsh/completions
ln -sf $DIR/shell/zsh-completions/_herdr ~/.zsh/completions/_herdr

install -d ~/.oh-my-zsh/themes
ln -sf $DIR/shell/zsh-theme/my-dpoggi.zsh-theme ~/.oh-my-zsh/themes/

# git
ln -sf $DIR/git/.gitconfig ~/.gitconfig
ln -sf $DIR/git/.gitconfig_commit_template ~/.gitconfig_commit_template
ln -sf $DIR/git/.gitignore_global ~/.gitignore_global

install -d ~/.git_templates/hooks
ln -sf $DIR/git/.git_templates/hooks/post-checkout ~/.git_templates/hooks/post-checkout
ln -sf $DIR/git/.git_templates/hooks/commit-msg ~/.git_templates/hooks/commit-msg

# peco
install -d ~/.peco
ln -sf $DIR/terminal/peco/config.json ~/.peco/config.json

# tig
ln -sf $DIR/terminal/tig/.tigrc ~/.tigrc
ln -sf $DIR/terminal/tig/tigrc-popup ~/.tigrc-popup

# tmux
install -d ~/.config/tmux-powerline/themes
ln -sf $DIR/terminal/tmux/.tmux.conf ~/.tmux.conf
ln -sf $DIR/terminal/tmux/.tmux-powerlinerc ~/.config/tmux-powerline/config.sh
ln -sf $DIR/terminal/tmux/mytheme.sh ~/.config/tmux-powerline/themes/mytheme.sh

# herdr
install -d ~/.config/herdr
ln -sf $DIR/terminal/herdr/config.toml ~/.config/herdr/config.toml
# config.toml resolves relative sound paths from ~/.config/herdr, not from its
# symlink target
install -d ~/.config/herdr/sounds
ln -sf $DIR/terminal/herdr/sounds/silent.mp3 ~/.config/herdr/sounds/silent.mp3
# workspace-history: record the workspace focus order for herdr-workspace-picker
if command -v herdr >/dev/null; then
  herdr plugin link $DIR/terminal/herdr/plugins/workspace-history >/dev/null
fi

# hunk
install -d ~/.config/hunk
ln -sf $DIR/terminal/hunk/config.toml ~/.config/hunk/config.toml

# gwm (git worktree manager)
install -d ~/.config/gwm
ln -sf $DIR/terminal/gwm/config.toml ~/.config/gwm/config.toml

# television (tv fuzzy finder)
install -d ~/.config/television
ln -sf $DIR/terminal/television/config.toml ~/.config/television/config.toml

# vifm
install -d ~/.vifm
ln -sf $DIR/terminal/vifm/vifmrc ~/.vifm/vifmrc

# lesskey
ln -sf $DIR/terminal/less/.lesskey ~/.lesskey

# aspell
ln -sf $DIR/tool/aspell/.aspell.conf ~/.aspell.conf

# GNU global
ln -sf $DIR/tool/global/.globalrc ~/.globalrc

# Gradle
install -d ~/.gradle
ln -sf $DIR/tool/gradle/gradle.properties ~/.gradle/gradle.properties

# markdownlint
install -d ~/.config/markdownlint
ln -sf $DIR/tool/markdownlint/markdownlint.jsonc ~/.config/markdownlint/config

# hammerspoon
# init.lua only requires the modules next to it; see tool/hammerspoon/README.md
install -d ~/.hammerspoon
ln -sf $DIR/tool/hammerspoon/init.lua ~/.hammerspoon/init.lua
ln -sf $DIR/tool/hammerspoon/chrome-vertical-tab-sidebar-toggle.lua ~/.hammerspoon/chrome-vertical-tab-sidebar-toggle.lua

# vim
ln -sf $DIR/vim/.vimrc ~/.vimrc

# k9s
# ($ k9s info)
install -d ~/Library/Application\ Support/k9s
ln -sf $DIR/terminal/k9s/hotkeys.yaml ~/Library/Application\ Support/k9s/hotkeys.yaml

# ghostty
install -d ~/Library/Application\ Support/com.mitchellh.ghostty
ln -sf $DIR/tty/ghostty/config.ghostty ~/Library/Application\ Support/com.mitchellh.ghostty/config.ghostty

# script
install -d ~/.local/bin
# https://developer.atlassian.com/blog/2015/03/emacs-intellij/
ln -sf $DIR/script/openinemacs ~/.local/bin/openinemacs
# https://www.iterm2.com/documentation-images.html
ln -sf $DIR/script/imgls ~/.local/bin/imgls
# https://qiita.com/kiritex/items/786dbed4b7a2a22cbb89
ln -sf $DIR/script/imgcat_tmux ~/.local/bin/imgcat
# convert snake_case to UpperCamelCase or lowerCamelCase
ln -sf $DIR/script/_2U ~/.local/bin/_2U
ln -sf $DIR/script/_2l ~/.local/bin/_2l
ln -sf $DIR/script/c2_ ~/.local/bin/c2_
ln -sf $DIR/script/c2_ ~/.local/bin/c2_

ln -sf $DIR/script/cursor_usage.py ~/.local/bin/cursor-usage

# herdr-unread: focus the next agent pane needing attention (blocked > done)
ln -sf $DIR/script/herdr-unread ~/.local/bin/herdr-unread

# herdr-workspace-picker: fuzzy-pick a herdr workspace and focus it (ctrl+alt+l)
ln -sf $DIR/script/herdr-workspace-picker ~/.local/bin/herdr-workspace-picker

# zplug-cache-rebuild: force a clean single-writer regeneration of the zplug
# cache, then report whether any entry ended up duplicated.
ln -sf $DIR/script/zplug-cache-rebuild ~/.local/bin/zplug-cache-rebuild

# with-socktainer: run a command with DOCKER_HOST pointed at socktainer, so
# compose-driven Makefile targets work without Rancher Desktop.
ln -sf $DIR/script/with-socktainer ~/.local/bin/with-socktainer
