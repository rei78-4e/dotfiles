#!/usr/bin/env python3

import os
import sys

# niri の spawn-sh は cwd がこのディレクトリにならないため、
# 隣の general_cmd_p.py を import できるよう自分の場所を sys.path に足す。
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import general_cmd_p

home = os.path.expanduser("~")
script = home + "/dotfiles/script/"
# kitty = home + "~/dotfiles/.config/kitty/"
slide_dev = home + "/Develop/linux_slide/"

cmds = {
    " Lock":                       ["loginctl", "lock-session"],
    "󰗽 Logout":                     ["niri", "msg", "action", "quit", "--skip-confirmation"],
    "󰜉 Reboot":                     ["reboot"],
    "󰔎 Toggle theme light-dark":    ["bash", script + "toggle_theme.sh"],
    "󰸉 Random wallpaper":           ["noctalia", "msg", "wallpaper-random"],
    "󱎐 Launch white in kitty":      ["kitty", "--config", home + "/dotfiles/.config/kitty/light.conf"],
}

general_cmd_p.pa(cmds)
