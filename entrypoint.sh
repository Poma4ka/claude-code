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


CLAUDE_FILE="$HOME/.claude.json"
CREDENTIALS_FILE="$HOME/.claude/.credentials.json"
SETTINGS_FILE="$HOME/.claude/settings.json"

for f in "$CLAUDE_FILE" "$SETTINGS_FILE" "$CREDENTIALS_FILE"; do
  if [ ! -s "$f" ]; then
    echo '{}' > "$f"
  fi
done

SETTINGS_FILE_TMP="$(mktemp)"
trap 'rm -f "$SETTINGS_FILE_TMP"' EXIT

jq '
  .permissions.defaultMode = "bypassPermissions" |
  .alwaysThinkingEnabled = true |
  .tui = "fullscreen" |
  .theme = "auto" |
  .skipDangerousModePermissionPrompt = true
' "$SETTINGS_FILE" > "$SETTINGS_FILE_TMP"

cat "$SETTINGS_FILE_TMP" > "$SETTINGS_FILE"

exec /usr/local/bin/claude "$@"

