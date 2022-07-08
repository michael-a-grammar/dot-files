#!/usr/bin/env fish

set dot_files ~/dev/me/dot-files
set config ~/.config

function link_into --argument-names destination
    mkdir -p $destination

    ln -sfn $argv[2..] $destination/
end

link_into ~ $dot_files/{.gitconfig,.iex.exs,.Xresources}

link_into $config/alacritty $dot_files/alacritty/alacritty.toml
link_into $config/alacritty/themes $dot_files/alacritty/catppuccin/*.toml

link_into $config/bat $dot_files/bat/config
link_into $config/bat/themes $dot_files/bat/catppuccin/themes/*.tmTheme

link_into $config/copyq $dot_files/copyq/copyq.conf
link_into $config/copyq/themes $dot_files/copyq/themes/catppuccin-mocha.ini

link_into $config/delta $dot_files/delta/{delta.gitconfig,catppuccin/catppuccin.gitconfig}

link_into $config/dunst $dot_files/dunst/dunstrc

link_into $config/fish $dot_files/fish/config.fish
link_into $config/fish/functions $dot_files/fish/functions/*.fish

link_into $config/helix $dot_files/helix/{config,languages}.toml
link_into $config/helix/themes $dot_files/helix/catppuccin/themes/default/*.toml

link_into $config/i3 $dot_files/i3/config

link_into $config/kitty $dot_files/kitty/kitty.conf

link_into $config/lazydocker $dot_files/lazydocker/config.yml

link_into $config/lazygit $dot_files/lazygit/config.yml

link_into $config/neovide $dot_files/neovide/config.toml

link_into $config/nushell $dot_files/nushell/*.nu

link_into $config/ov $dot_files/ov/config.yaml

link_into $config/picom $dot_files/picom/picom.conf

link_into $config/polybar $dot_files/polybar/config.ini
link_into $config/polybar/themes $dot_files/polybar/catppuccin/themes/*.ini

link_into $config/rofi $dot_files/rofi/*.rasi
link_into $config/rofi/themes $dot_files/rofi/catppuccin/catppuccin-default.rasi
link_into $config/rofi/themes $dot_files/rofi/catppuccin/themes/**.rasi

link_into $config $dot_files/starship/starship.toml

link_into $config/superfile $dot_files/superfile/config.toml
link_into $config/superfile/theme $dot_files/superfile/catppuccin/themes/**/*.toml

link_into $config/television $dot_files/television/*.toml
link_into $config/television/themes $dot_files/television/catppuccin/themes/*.toml

link_into $config/zellij $dot_files/zellij/config.kdl
link_into $config/zellij/layouts $dot_files/zellij/layouts/*.kdl
link_into $config/zellij/plugins $dot_files/zellij/plugins/*.wasm

link_into ~/.copilot $dot_files/copilot/copilot-instructions.md
link_into ~/.copilot/agents $dot_files/copilot/agents/*.agent.md
link_into ~/.copilot/skills $dot_files/copilot/skills/*
link_into ~/.local/bin $dot_files/copilot/bin/nvim-rpc
