#!/usr/bin/env bash
set -euo pipefail

claude_json="$HOME/.claude.json"
[[ -f $claude_json ]] || exit 0

tmp="$(mktemp "$claude_json.XXXXXX")"
trap 'rm -f "$tmp"' EXIT
jq --slurpfile mcp "$HOME/.agents/mcp.json" \
  '.mcpServers = $mcp[0].mcpServers | del(.projects[]?.mcpServers)' "$claude_json" >"$tmp"
cmp -s "$tmp" "$claude_json" || mv "$tmp" "$claude_json"
