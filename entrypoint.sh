#!/bin/bash

set -e

if [ "$HOME" = "/" ] || [ -z "$HOME" ]; then
    export HOME=/home/claude
fi

if [ ! -f "$HOME/.gitconfig" ]; then
    git config --global user.name "Claude Agent"
    git config --global user.email "claude@localhost"
fi

exec /usr/local/bin/claude "${CLAUDE_ARGS[@]}"

