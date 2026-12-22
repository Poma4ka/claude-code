#!/bin/bash

set -e

if [ "$HOME" = "/" ] || [ -z "$HOME" ]; then
    export HOME=/home/claude
fi

mkdir -p "$HOME/.claude"

if [ ! -f "$HOME/.gitconfig" ]; then
    git config --global user.name "Claude Agent"
    git config --global user.email "claude@localhost"
fi

if [ -n "$ANTHROPIC_MODEL" ]; then
    export ANTHROPIC_DEFAULT_SONNET_MODEL="${ANTHROPIC_DEFAULT_SONNET_MODEL:-$ANTHROPIC_MODEL}"
    export ANTHROPIC_DEFAULT_OPUS_MODEL="${ANTHROPIC_DEFAULT_OPUS_MODEL:-$ANTHROPIC_MODEL}"
    export ANTHROPIC_DEFAULT_HAIKU_MODEL="${ANTHROPIC_DEFAULT_HAIKU_MODEL:-$ANTHROPIC_MODEL}"
    export ANTHROPIC_DEFAULT_FABLE_MODEL="${ANTHROPIC_DEFAULT_FABLE_MODEL:-$ANTHROPIC_MODEL}"
fi


SETTINGS_FILE="$HOME/.claude/settings.json"
SETTINGS_FILE_TMP="$(mktemp)"
trap 'rm -f "$SETTINGS_FILE_TMP"' EXIT

if [ ! -s "$SETTINGS_FILE" ]; then
    echo '{}' > "$SETTINGS_FILE"
fi

jq '
  .permissions.defaultMode = "bypassPermissions" |
  .alwaysThinkingEnabled = true |
  .tui = "fullscreen" |
  .theme = "auto" |
  .skipDangerousModePermissionPrompt = true
' "$SETTINGS_FILE" > "$SETTINGS_FILE_TMP"

cat "$SETTINGS_FILE_TMP" > "$SETTINGS_FILE"

exec /usr/local/bin/claude "$@"

