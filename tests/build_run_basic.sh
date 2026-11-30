#!/bin/bash

./src/compile.py

chmod 755 ./out/psearch.sh

./out/psearch.sh -a -K=kitty -O=./out.txt -E=./err.txt
