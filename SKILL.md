---
name: 72hr-board
description: Use whenever work touches a 72HR project board - reading, adding, moving or commenting on tasks, task keys such as H012 or SAFAI-H012, subtasks, milestones, linking a repository to a board, or running the h72 command line. Covers signing in, the h72 commands, how cards move, and what each exit code means.
---

# 72HR board

72HR keeps a project's tasks on a board. You read and update it with `h72`, the
72HR command line. Every task has a key issued by the server: `H012` inside its
project, `SAFAI-H012` (project code first) anywhere. Never invent or reuse one.

## Before you start

- `h72 --version` fails: h72 is not installed. Tell the person to run
  `curl -fsSL https://<their 72HR>/h72/install.sh | sh -s https://<their 72HR>`
  (for 72hr.app: `curl -fsSL https://72hr.app/h72/install.sh | sh -s https://72hr.app`).
- Not signed in (exit code 3): ask the person to run `h72 login`. It opens the
  browser, they tick the projects, and h72 saves its own connection. Do not run
  it for them unattended and do not ask them for a key.
- Scripts and CI use `H72_KEY`, `H72_API` and `H72_PROJECT` instead of a login.
- Never print, log, echo or write the key into a file, commit, comment or message.

## Which project

In order: `-p CODE`, `H72_PROJECT`, the repository's own link, its `.h72.json`,
and outside a repository the default. A repository with no link stops and says
so. Link one with `h72 link CODE`; `h72 link CODE --shared` writes `.h72.json`
so every clone and CI job uses the same board (commit that file).
`h72 projects` lists the codes. A full key (`SAFAI-H012`) works from any folder.

## Commands

```
h72 status --all                       the board: open tasks, everyone's (without --all: yours)
h72 add "title" --to email --est 4h --phase CODING [--due YYYY-MM-DD] [-m "notes"]
h72 start H012                         In progress (also: review, done, todo)
h72 block H012 -m "why"                Blocked, with the reason
h72 comment H012 "what changed"
h72 link CODE --shared                 link this repository for everyone
h72 whoami, h72 projects
```

Every command takes `--json` (one JSON document on stdout, errors as JSON on
stderr): use it whenever you parse output. `--dry-run` says what would change
and changes nothing: use it to preview a bulk change.

### Subtasks

Break work into subtasks, not checklists in a description.

```
h72 add "title" --parent H012          a subtask of H012 (takes its milestone and feature)
h72 subtasks H012                      list H012's subtasks
h72 split H012                         turn the "- [ ] ..." / "[] ..." lines in H012's description into subtasks
```

### Milestones

```
h72 milestones                         list them
h72 milestone add "name" --due 2027-02-14
h72 add "title" ... --milestone "name" file a task under one
```

## Writing a task

Short is the rule. A card is read on a phone, in a column a few words wide.

- **Title:** what gets done, in plain words, under 70 characters. Start with the
  thing or a verb: "Trainer inbox and reminders", "Fix login on Safari".
  No ticket or package codes, file paths, routes, PR numbers or brackets in the
  title; put those in a label (`tr-no-70`) or the description.
- **Description:** at most 3 short lines: what done looks like, and one link or
  path if it helps. No lists of files, routes or endpoints, no copied plans, no
  "claimed by" notes (the board records who and when).
- **Steps:** each step someone can own is a subtask (`h72 add "step" --parent H012`),
  never a checklist in the description. Subtask titles follow the same rule.
- Too much to say? The detail belongs in the code, the PR or a comment, not
  the card.

## Rules

- Read the board (`h72 status --all`) before you change it. Never add a task
  that is already there: match on the title first.
- When you finish a piece of work, move its card and leave a short comment
  saying what changed (`h72 done H012` then `h72 comment H012 "..."`).
- Move a card when the thing is true, not when you intend it: review means
  pushed and reviewable; done means merged and checked.
- Cards move one step at a time: TODO → CLAIMED → IN_PROGRESS → IN_REVIEW → DONE.
  h72 walks the steps for you. IN_REVIEW can go back to IN_PROGRESS. TODO is
  reachable only from BLOCKED or CLAIMED. DONE is final.
- Blocking needs a reason: `h72 block H012 -m "waiting for the client's API"`.
- Phase is one of CODING, TESTING, QA, DEPLOY, SECURITY, TRAFFIC.
- Priority is HIGHEST, HIGH, MEDIUM, LOW or LOWEST.
- Dates are YYYY-MM-DD. Keep each task to three days of work or less.

## Exit codes

| Code | Means | Do |
|---|---|---|
| 0 | done | |
| 1 | other error | read the message |
| 2 | usage | fix the command |
| 3 | key refused (expired, revoked, unknown) | tell the person to run `h72 login` |
| 4 | no access to that project or route | stop and say so; do not retry |
| 5 | not found | check the key and project (`h72 status --all`) |
| 6 | no connection | retry later; say the board was not updated |
| 7 | server error | retry once, then say so |
| 8 | refused by a board rule | read the message: usually a step skipped or a final state |

## Commits

In a commit message, `H012` names the task; `fixes H012` (or closes, done,
resolves) marks it done when the project sends commits to the board. If a
repository has its own rule for commit messages, follow that rule.

## Reporting

Say what happened, not what you expect: "added SAFAI-H031, moved SAFAI-H012 to
review (h72 answered 0)". If a step was not checked, say so.
