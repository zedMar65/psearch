#!/bin/python

import fnmatch
import os

INFO = True
LOGS = False
WARNINGS = False

def log(msg, prot="i") -> None:
    match prot:
        case "i":
            if INFO:
                print(msg)
        case "l":
            if LOGS:
                print(f"LOG: {msg}")
        case "w":
            if WARNINGS:
                print(f"WARNING: {msg}")


def bompile(template_path, ARGS, out_path = None) -> str:
    script_buf = ""
    line_num = 0
    with open(template_path, "r") as script_fd:
        for line in script_fd.readlines():
            line_num += 1
            if fnmatch.fnmatch(line, "*!{_*_}*"):
                arg = line.split("_")[1]
                log(arg)
                if arg in ARGS.keys():
                    script_buf += ARGS[arg]
                else:
                    log(f"Unmached argument in script: {arg}, line: {line_num}", "w")
            else:
                script_buf += line
    if out_path != None:
        with open(out_path, "w") as write_fd:
            write_fd.write(script_buf)
    else:
        return script_buf
