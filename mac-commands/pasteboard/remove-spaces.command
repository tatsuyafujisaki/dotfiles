#!/bin/zsh
pbpaste | sed -e 's/ //g' -e 's/　//g' | pbcopy
