#!/bin/zsh
nohup android emulator start $(android emulator list | tail --lines=1) &
