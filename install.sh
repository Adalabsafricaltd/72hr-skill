#!/bin/sh
# Install the 72hr-board skill for Claude Code:
#   curl -fsSL https://<your 72HR>/h72/skill.sh | sh -s https://<your 72HR>
# Puts SKILL.md and README.md in ~/.claude/skills/72hr-board (every project),
# or with --project in ./.claude/skills/72hr-board (this folder only).
# Run it again to update.
set -e
ORIGIN=""
WHERE="${CLAUDE_SKILLS_DIR:-$HOME/.claude/skills}"
for a in "$@"; do
  case "$a" in
    --project) WHERE="$(pwd)/.claude/skills" ;;
    -h|--help) echo "Use: curl -fsSL https://<your 72HR>/h72/skill.sh | sh -s -- [--project] [https://<your 72HR>]"; exit 0 ;;
    -*) echo "Unknown option $a. Use: sh -s -- [--project] [https://<your 72HR>]" >&2; exit 2 ;;
    *) ORIGIN="$a" ;;
  esac
done
ORIGIN="${ORIGIN:-${H72_ORIGIN:-https://72hr.app}}"
ORIGIN=$(printf %s "$ORIGIN" | sed -E 's#^(https?):/*#\1://#; s#/+$##; s#/api/v1$##')
case "$ORIGIN" in http://*|https://*) ;; *) ORIGIN="https://$ORIGIN" ;; esac
command -v curl >/dev/null 2>&1 || { echo "The skill installer needs curl" >&2; exit 1; }
DIR="$WHERE/72hr-board"
mkdir -p "$DIR"
# Both files are downloaded whole and checked before they replace the old ones.
for f in SKILL.md README.md; do
  curl -fsSL --retry 3 "$ORIGIN/h72/skill/$f" -o "$DIR/$f.new" || { rm -f "$DIR"/*.new; echo "Could not download $ORIGIN/h72/skill/$f; nothing was changed" >&2; exit 1; }
done
head -n 1 "$DIR/SKILL.md.new" | grep -q '^---' || { rm -f "$DIR"/*.new; echo "$ORIGIN/h72/skill/SKILL.md is not a skill file; nothing was changed" >&2; exit 1; }
for f in SKILL.md README.md; do mv "$DIR/$f.new" "$DIR/$f"; done
echo "Installed the 72hr-board skill in $DIR"
echo "Claude Code picks it up in its next session."
if ! command -v h72 >/dev/null 2>&1; then
  echo "The skill uses the h72 command line, which is not installed here. Install it and sign in:"
  echo "  curl -fsSL $ORIGIN/h72/install.sh | sh -s $ORIGIN"
  echo "  h72 login"
fi
