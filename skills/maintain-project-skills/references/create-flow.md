# Create a project skill

Read before drafting a new skill. It decides whether the skill is worth having, what goes in
it, and where it lives.

## Contents

- [Worth-it test](#worth-it-test)
- [Extract the workflow](#extract-the-workflow)
- [Layout](#layout)
- [Location](#location)
- [Writing scripts](#writing-scripts)
- [Writing the body](#writing-the-body)

## Worth-it test

Create a skill only when all of these hold:

1. **Repeatable.** It has happened at least twice, or the user says it recurs.
2. **Not obvious.** A capable agent reading the repo would get it wrong, slow or
   inconsistent: project-specific commands, an order that matters, a trap someone hit.
3. **More than a line.** Three or more steps, or one fragile command with flags and checks. A
   single rule or command is an instruction-file line (maintain-agents-md), not a skill.
4. **Not already covered.** No project skill, README section or instruction line already says
   it. If one partly does, update that instead.

Name the test that fails when you drop a candidate.

## Extract the workflow

- Take the steps from what actually ran in this session and the project's files: the
  commands, their order, the inputs that varied between runs, and how success was checked.
- Keep the failures: each wrong turn that cost time becomes a pitfall line with its fix.
- Parameterize what varied (a version, an environment, a path) as the skill's arguments.
- Mark a step you did not see succeed as unverified.
- Ask the user only for what the session cannot show (for example who may run a production
  step), within one question batch, and only when the gap changes the draft.

## Layout

Follow the Agent Skills format:

- `<name>/SKILL.md` with frontmatter `name` and `description`; `name` is lowercase letters,
  digits and single hyphens, at most 64 characters, and equals the folder name. Prefer a
  verb-object name (`release-docs`, `seed-test-db`) that does not collide with an installed
  skill.
- The description, at most 1,024 characters, says what the skill does, when to use it and
  when not to. It is how an agent finds the skill, so name the trigger words a user would say.
- Optional `compatibility` (at most 500 characters) for required tools; `argument-hint` only
  when the project's harness uses it.
- SKILL.md stays under 500 lines and holds the steps. Detail read only sometimes (a long
  table, a troubleshooting list, an API contract) moves to `references/<topic>.md`, named
  from SKILL.md with when to read it.
- A deterministic sequence the agent would otherwise retype goes in `scripts/<task>.sh`
  (or the project's own language when the project has no shell scripts), named from SKILL.md
  with its arguments.
- Add a reference or script only when it earns its place; a short skill is a SKILL.md alone.

## Location

Existing skills stay where they are. For a new skill:

1. A project that already keeps project-owned skills in one directory: use it.
2. Otherwise the running harness's project directory: `.claude/skills/` for Claude Code,
   `.agents/skills/` for Codex, Pi, Antigravity, Cursor, Gemini CLI, Copilot and OpenCode.
3. In the proposal, offer the alternatives in one line: the other directory, or both — the
   real folder in `.agents/skills/<name>/` with a relative symlink
   `.claude/skills/<name>` → `../../.agents/skills/<name>` so every harness sees one copy.
   Mention that symlinks may not survive on Windows checkouts.

Recommend the default first. Write only the location the user approves.

## Writing scripts

- Bash: `#!/usr/bin/env bash` and `set -euo pipefail`, a usage line on `-h` or missing
  arguments, quoted expansions, non-zero exit with a message on failure.
- Resolve paths from the script's own folder or the project root, never from the caller's
  current directory by accident.
- No secrets: read them from named environment variables and fail clearly when unset.
- A destructive or outward step (delete, deploy, publish, push, drop) prints what it will do
  and requires an explicit flag or confirmation; the SKILL.md tells the agent to show the
  exact command to the user first.
- Check with `bash -n` and `shellcheck` when installed. Run the script only when it reads
  only or has a dry-run mode, and say which in the proposal.

## Writing the body

- Imperative steps in order, each with the exact command and how to tell it worked.
- A "Pitfalls" list from the session's failures; a "When not to use" line.
- Name tools in harness-neutral words when the project is used from more than one harness; a
  tool that exists in one harness only is labelled with that harness and given a fallback.
- No restating the README or the instruction file: link or name them instead.
