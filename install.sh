#!/usr/bin/env sh

stow --dotfiles .
rm -rf ./tmux/plugins
git clone https://github.com/tmux-plugins/tpm ~/.config/tmux/plugins/tpm
./gen-italics-terminfo.sh
