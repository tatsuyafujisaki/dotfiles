#!/bin/zsh
pbpaste | sed -E 's/ |　//g' | pbcopy
