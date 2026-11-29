#!/bin/python
import json
import os

from bompile import bompile

WARNINGS = True
LOGS = True
INFO = True
#WARNING: $KEYWORD PART IS SUPER PRONE TO INJECTIONS, USE ONLY WITH PROPPERLY CONFIGURED PERMISIONS
#PROTOCOLS = {
#    "pacman": "pacman -aQqs $KEYWORD",
#    "flatpak": "flatpak list --columns=application | grep $KEYWORD", 
#    "snap": "snap list | grep $KEYWORD | awk 'NR > 1 {print $1}'"
#}

DIR_PATH = os.path.dirname(os.path.realpath(__file__))
SCRIPT_PATH = os.path.join(DIR_PATH, "template.sh")
OUT_PATH = os.path.join(DIR_PATH, "../out/pacsearch.sh")
PRO_PATH = os.path.join(DIR_PATH, "../protocols.json")

with open(PRO_PATH, 'r') as f:
    PROTOCOLS = json.load(f)
    PROTOCOLS.pop("comment_")

ARGS={
    "flags":
    ''.join([f"readonly FLAG_{key}=$((1 << {list(PROTOCOLS.keys()).index(key)}))\n" for key in PROTOCOLS.keys()]) + 
    f"\nALL_FLAG=$((FLAGS {''.join([f"| FLAG_{key}" for key in PROTOCOLS.keys()])}))",
    "case":
    ''.join([f"--{key}|-{key[0]}) FLAGS=$(($FLAGS|$FLAG_{key}));\
        shift ;;\n" for key in PROTOCOLS.keys()]),
    "find":
    ''.join([f"if (( ( $FLAG_{key} & $FLAGS ) == $FLAG_{key} ));\
        then\necho {key}:[ >> $RES_F\n\
        {PROTOCOLS[key]} 1>> $RES_F 2> $ERR_F &\
        \nspinner $! \"{key} \"\n wait $!\
        \necho ], >> $RES_F\n\
        \nfi\n" for key in PROTOCOLS.keys()])
}


if not os.path.exists(OUT_PATH):
    os.mkdir(os.path.dirname(OUT_PATH))

bompile(SCRIPT_PATH, ARGS, OUT_PATH)
