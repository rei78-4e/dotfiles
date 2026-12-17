#!/usr/bin/env python3

"""Small helper for showing command options in rofi and running the selection.

Usage:
    from general_cmd_p import pa

    pa({
        "Open terminal": ["alacritty"],
        "Lock screen": ["loginctl", "lock-session"],
    })

The dictionary key is the label shown in rofi.
The dictionary value is the command (argv list) executed by subprocess.run.
"""

import subprocess

def pa(cmds: dict[str,list[str]], fallback=None):
    """Show command labels in rofi and execute the selected command.

    If the input matches no label and `fallback` is given, it is called with
    the raw input string (including unmatched text typed by the user).
    """
    keys_list = "\n".join(cmds.keys())
    cmd_res = subprocess.run(
        ["rofi", "-dmenu", "-i", "-p", "󰘳 "],
        input=keys_list, text=True, capture_output=True
    )

    if cmd_res.returncode != 0:
        exit(0)

    selection = cmd_res.stdout.strip()
    choice = cmds.get(selection)
    if choice is not None:
        subprocess.run(choice)
    elif selection and fallback is not None:
        fallback(selection)
    else:
        print("not chosen")
