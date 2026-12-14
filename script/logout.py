#!/usr/bin/env python3

import os
import sys

# cmd_p.py と同様、cwd に依存せず隣の general_cmd_p.py を import する。
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import general_cmd_p

# rofi を Esc で閉じれば general_cmd_p.pa が何も実行せず終了するため、
# Cancel の項目は不要（["exit"] は実行ファイルではないので落ちていた）。
cmds = {
    "󰗽 Logout": ["niri", "msg", "action", "quit", "--skip-confirmation"],
    "󰜉 Reboot": ["reboot"],
    " Lock":   ["loginctl", "lock-session"],
}

general_cmd_p.pa(cmds)
