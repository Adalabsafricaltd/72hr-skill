#!/bin/sh
# Install the 72hr-board instructions for your AI coding agent.
#   curl -fsSL https://<your 72HR>/h72/skill.sh | sh -s -- [--for AGENT] [--project] [https://<your 72HR>]
#
# AGENT is one of:
#   claude   Claude Code skill: ~/.claude/skills/72hr-board (default; --project: ./.claude/skills)
#   agents   AGENTS.md in this folder (Codex, and other agents that read AGENTS.md)
#   cursor   ./.cursor/rules/72hr-board.mdc
#   copilot  ./.github/instructions/72hr-board.instructions.md (GitHub Copilot)
#   gemini   GEMINI.md in this folder (Gemini CLI)
#   all      every one of the above
# Everything but the Claude skill is written in the current folder: run it at
# the top of the repository and commit the files.
# Run it again to update: a block it wrote before is replaced, nothing else is touched.
set -e
USAGE="Use: sh -s -- [--for claude|agents|cursor|copilot|gemini|all] [--project] [https://<your 72HR>]"
ORIGIN=""
FOR="claude"
PROJECT=""
while [ $# -gt 0 ]; do
  case "$1" in
    --project) PROJECT=1 ;;
    --for) shift; FOR="${1:-}" ;;
    --for=*) FOR="${1#--for=}" ;;
    -h|--help) echo "$USAGE"; exit 0 ;;
    -*) echo "Unknown option $1. $USAGE" >&2; exit 2 ;;
    *) ORIGIN="$1" ;;
  esac
  shift
done
case "$FOR" in claude|agents|codex|cursor|copilot|gemini|all) ;; *) echo "Unknown agent '$FOR'. Use claude, agents, cursor, copilot, gemini or all." >&2; exit 2 ;; esac
[ "$FOR" = "codex" ] && FOR="agents"
ORIGIN="${ORIGIN:-${H72_ORIGIN:-https://72hr.app}}"
ORIGIN=$(printf %s "$ORIGIN" | sed -E 's#^(https?):/*#\1://#; s#/+$##; s#/api/v1$##')
case "$ORIGIN" in http://*|https://*) ;; *) ORIGIN="https://$ORIGIN" ;; esac
command -v curl >/dev/null 2>&1 || { echo "The installer needs curl" >&2; exit 1; }

TMP=$(mktemp -d 2>/dev/null || mktemp -d -t h72skill)
trap 'rm -rf "$TMP"' EXIT
# Both files are downloaded whole and checked before anything is written.
for f in SKILL.md README.md; do
  curl -fsSL --retry 3 "$ORIGIN/h72/skill/$f" -o "$TMP/$f" || { echo "Could not download $ORIGIN/h72/skill/$f; nothing was changed" >&2; exit 1; }
done
head -n 1 "$TMP/SKILL.md" | grep -q '^---' || { echo "$ORIGIN/h72/skill/SKILL.md is not a skill file; nothing was changed" >&2; exit 1; }
# The instructions without Claude's frontmatter, for every other agent.
awk 'NR==1 && /^---/ {fm=1; next} fm && /^---/ {fm=0; next} !fm' "$TMP/SKILL.md" > "$TMP/body.md"
DESC=$(sed -n 's/^description: //p' "$TMP/SKILL.md" | head -n 1)

START='<!-- 72hr-board:start (written by h72 skill.sh; run it again to update) -->'
END='<!-- 72hr-board:end -->'
# A shared file (AGENTS.md, GEMINI.md): our block between markers, replaced on update; the rest kept.
block() {
  file="$1"
  { echo "$START"; cat "$TMP/body.md"; echo "$END"; } > "$TMP/block.md"
  if [ -f "$file" ] && grep -q '^<!-- 72hr-board:start' "$file"; then
    awk -v blk="$TMP/block.md" '
      /^<!-- 72hr-board:start/ { while ((getline l < blk) > 0) print l; skip=1; next }
      /^<!-- 72hr-board:end -->/ { skip=0; next }
      !skip' "$file" > "$TMP/out"
    cat "$TMP/out" > "$file"
  else
    if [ -s "$file" ]; then printf '\n' >> "$file"; fi
    cat "$TMP/block.md" >> "$file"
  fi
  echo "Wrote the 72hr-board instructions into $file"
}
own() { mkdir -p "$(dirname "$1")"; cat > "$1"; echo "Wrote $1"; }

do_claude() {
  if [ -n "$PROJECT" ]; then WHERE="$(pwd)/.claude/skills"; else WHERE="${CLAUDE_SKILLS_DIR:-$HOME/.claude/skills}"; fi
  DIR="$WHERE/72hr-board"; mkdir -p "$DIR"
  cp "$TMP/SKILL.md" "$DIR/SKILL.md"; cp "$TMP/README.md" "$DIR/README.md"
  echo "Installed the Claude Code skill in $DIR (Claude Code picks it up in its next session)"
}
do_agents() { block "$(pwd)/AGENTS.md"; }
do_gemini() { block "$(pwd)/GEMINI.md"; }
do_cursor() {
  { printf -- '---\ndescription: %s\nalwaysApply: false\n---\n' "$DESC"; cat "$TMP/body.md"; } | own "$(pwd)/.cursor/rules/72hr-board.mdc"
}
do_copilot() {
  { printf -- '---\napplyTo: "**"\n---\n'; cat "$TMP/body.md"; } | own "$(pwd)/.github/instructions/72hr-board.instructions.md"
}

if [ "$FOR" = "all" ]; then do_claude; do_agents; do_cursor; do_copilot; do_gemini; else "do_$FOR"; fi

if ! command -v h72 >/dev/null 2>&1; then
  echo "These instructions use the h72 command line, which is not installed here. Install it and sign in:"
  echo "  curl -fsSL $ORIGIN/h72/install.sh | sh -s $ORIGIN"
  echo "  h72 login"
fi
