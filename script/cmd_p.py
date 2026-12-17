#!/usr/bin/env python3

import os
import subprocess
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
    "󰓃 Audio":                      [script + "system_control.sh", "audio"],
    "󰖩 Wi-Fi":                      [script + "system_control.sh", "wifi"],
    "󰂯 Bluetooth":                  [script + "system_control.sh", "bluetooth"],
    "󰃝 Brightness":                 [script + "system_control.sh", "brightness"],
    "󰐥 Power":                      [script + "system_control.sh", "power"],
}

def launch_opencode(text: str):
    # 先頭の ! や ? は rofi のファジーマッチを回避して opencode に渡すためのエスケープ
    prompt = text[1:] if text[:1] in ("!", "?") else text
    prompt = prompt.strip()
    if not prompt:
        return
    subprocess.run(
        ["kitty", "opencode", home, "-p", prompt],
        cwd=home,
    )


general_cmd_p.pa(cmds, fallback=launch_opencode)
