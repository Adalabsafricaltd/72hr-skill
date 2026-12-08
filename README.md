# 72hr-board

A [Claude Code](https://claude.com/claude-code) skill for [72HR](https://72hr.app)
project boards. With it, Claude Code keeps your board up to date while it works:
it reads the board before changing it, adds tasks and subtasks without
duplicates, moves cards one step at a time, comments on what changed, and stops
when a key is refused instead of retrying.

It works with any 72HR project, through the `h72` command line.

## Install

For every project on your computer:

    curl -fsSL https://72hr.app/h72/skill.sh | sh

For one project only (writes `./.claude/skills/72hr-board`, which you can commit
so everyone on the project gets it):

    curl -fsSL https://72hr.app/h72/skill.sh | sh -s -- --project

On your own 72HR, put its address last: `... | sh -s https://your-72hr`.

Or with git:

    git clone https://github.com/Adalabsafricaltd/72hr-skill ~/.claude/skills/72hr-board

To update, run the install command again (or `git pull` in that folder).
Claude Code picks the skill up in its next session.

## What it needs

The `h72` command line (Node.js 18 or newer), signed in:

    curl -fsSL https://72hr.app/h72/install.sh | sh -s https://72hr.app
    h72 login

`h72 login` opens your browser; you tick the projects and h72 saves its own
connection. In a repository, `h72 link CODE --shared` links it to its board for
everyone. Scripts and CI set `H72_KEY`, `H72_API` and `H72_PROJECT` instead of
signing in; make that connection by hand under You › Connect in 72HR.

## Files

- `SKILL.md`: the skill Claude Code reads.
- `install.sh`: the installer served at https://72hr.app/h72/skill.sh.

## License

MIT. See [LICENSE](LICENSE).
