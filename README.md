# 72hr-board: teach your AI coding agent the 72HR board

Instructions that let a coding agent keep a 72HR project board up to date with
the `h72` command line: read the board before changing it, add tasks and
subtasks without duplicates, move cards one step at a time, comment on what
changed, and stop when a key is refused instead of retrying.

`SKILL.md` is the instructions. It is a Claude Code skill, and the installer
writes the same text into the file each other agent reads.

## Install

| Agent | Command | Where it goes |
|---|---|---|
| Claude Code | `curl -fsSL https://72hr.app/h72/skill.sh \| sh` | `~/.claude/skills/72hr-board` (every project) |
| Codex, or any agent that reads AGENTS.md | `curl -fsSL https://72hr.app/h72/skill.sh \| sh -s -- --for agents` | `AGENTS.md` |
| Cursor | `curl -fsSL https://72hr.app/h72/skill.sh \| sh -s -- --for cursor` | `.cursor/rules/72hr-board.mdc` |
| GitHub Copilot | `curl -fsSL https://72hr.app/h72/skill.sh \| sh -s -- --for copilot` | `.github/instructions/72hr-board.instructions.md` |
| Gemini CLI | `curl -fsSL https://72hr.app/h72/skill.sh \| sh -s -- --for gemini` | `GEMINI.md` |
| All of them | `curl -fsSL https://72hr.app/h72/skill.sh \| sh -s -- --for all` | all of the above |

Everything except the Claude skill is written in the current folder: run the
command at the top of the repository and commit the file. In `AGENTS.md` and
`GEMINI.md` the instructions sit between `72hr-board:start` and
`72hr-board:end` markers; the rest of the file is left alone.

Claude Code for one project only: `... | sh -s -- --project` writes
`./.claude/skills/72hr-board`, which you can commit.

On another 72HR, put its address last: `... | sh -s -- --for cursor https://your-72hr`.
Run the same command again to update.

Or with git, for Claude Code:

    git clone https://github.com/Adalabsafricaltd/72hr-skill ~/.claude/skills/72hr-board

Any other agent: paste `SKILL.md`, without the lines between the first two
`---`, into the file or setting it reads its instructions from.

## What it needs

The `h72` command line, signed in:

    curl -fsSL https://72hr.app/h72/install.sh | sh -s https://72hr.app
    h72 login

`h72 login` opens the browser; you tick the projects and h72 saves its own
connection, which every agent on the computer uses. Scripts, CI and agents on a
server set `H72_KEY`, `H72_API` and `H72_PROJECT` instead.

## Files

- `SKILL.md`: what the agent reads.
- `install.sh`: the installer (the same as https://72hr.app/h72/skill.sh).
- `README.md`: this file.
