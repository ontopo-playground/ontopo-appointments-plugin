#!/usr/bin/env bash
# Release guard for the plugin.
#   1. Every manifest is valid JSON, and the Claude and Codex manifests carry the same name and version.
#   2. If anything users install changed since BASE (skills, commands, .mcp.json, manifests),
#      the version must differ from BASE's version. Claude Code and Codex cache installs by
#      version, so a change without a bump never reaches people who already installed it.
#
# Usage: scripts/check-release.sh [BASE]   (BASE = a commit; omit it to run check 1 only)
set -euo pipefail

CLAUDE=.claude-plugin/plugin.json
CODEX=.codex-plugin/plugin.json
SHIPPED=(skills commands .mcp.json .claude-plugin .codex-plugin)

fail() { echo "::error::$1" >&2; exit 1; }

for f in "$CLAUDE" "$CODEX" .claude-plugin/marketplace.json .mcp.json; do
  jq empty "$f" 2>/dev/null || fail "$f is not valid JSON."
done

name_claude=$(jq -r .name "$CLAUDE");   name_codex=$(jq -r .name "$CODEX")
ver_claude=$(jq -r .version "$CLAUDE"); ver_codex=$(jq -r .version "$CODEX")

[ "$name_claude" = "$name_codex" ] || fail "Plugin names differ: $CLAUDE has \"$name_claude\", $CODEX has \"$name_codex\"."
[ "$ver_claude" = "$ver_codex" ]   || fail "Versions differ: $CLAUDE has $ver_claude, $CODEX has $ver_codex. Set both to the same version."
[[ "$ver_claude" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || fail "Version \"$ver_claude\" is not MAJOR.MINOR.PATCH."

echo "Manifests agree: $name_claude $ver_claude"

BASE=${1:-}
if [ -z "$BASE" ] || [[ "$BASE" =~ ^0+$ ]] || ! git cat-file -e "$BASE^{commit}" 2>/dev/null; then
  echo "No earlier commit to compare with; skipping the version-bump check."
  exit 0
fi

changed=$(git diff --name-only "$BASE" HEAD -- "${SHIPPED[@]}")
if [ -z "$changed" ]; then
  echo "Nothing users install changed since ${BASE:0:7}; no bump needed."
  exit 0
fi

ver_base=$(git show "$BASE:$CLAUDE" 2>/dev/null | jq -r .version 2>/dev/null || echo "")
if [ "$ver_base" = "$ver_claude" ]; then
  echo "Changed since ${BASE:0:7}:" >&2
  echo "$changed" | sed 's/^/  /' >&2
  fail "These files reach users, but the version is still $ver_claude. Bump \"version\" in both $CLAUDE and $CODEX (e.g. to the next patch) so installed copies update."
fi

echo "Version bumped ${ver_base:-none} -> $ver_claude for:"
echo "$changed" | sed 's/^/  /'
