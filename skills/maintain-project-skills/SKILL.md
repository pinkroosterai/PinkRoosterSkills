---
name: maintain-project-skills
description: Creates a project-scoped agent skill (SKILL.md with optional scripts and reference files) for a repeatable workflow, or updates an existing project skill with lessons learned in the session, always proposing the change and waiting for the user's approval before writing. Use when a multi-step project workflow has been done or requested more than once, the user says this is how the project always does something, or a project skill in use proved wrong, incomplete or outdated. Not for project facts that belong in AGENTS.md (maintain-agents-md), user-level, plugin or installer-managed skills, one-off tasks, or enforcing rules with hooks or permissions.
argument-hint: "[create <workflow>, update <skill> <lesson>, or leave empty to propose from this session]"
license: MIT
compatibility: Needs a filesystem; Bash and awk run the bundled skill check. A question tool is used when the harness has one. git is optional, for spotting installer-managed skills.
---

# Maintain project skills

Turn what this session learned into project skills a future agent can reuse: a new skill for a
repeatable workflow, or a precise edit to an existing project skill when it proved wrong or
incomplete. Every change is a proposal first; nothing is written until the user says yes.

Invocation: `/maintain-project-skills create release the docs site`, `/maintain-project-skills
update deploy-staging the migrate step needs --wait`, or with no argument to propose from the
session. Most runs start without a command: the model notices a workflow or a lesson worth
keeping (see "When this skill starts itself").

## Delegation

Nothing is delegated. Inventory, drafting, the proposal, the write and the checks are yours.

## Session and persistence rules

User instructions and project rules take precedence. Use the skill's name in natural
language when its slash syntax is unavailable; Codex uses `$name`, Pi `/skill:name`, and
Claude Code `/name` (or the installed plugin namespace). A named next skill may not be
installed: report the next outcome in plain language instead of assuming it is available.
Question batches must fit the actual tool limits. For asynchronous tools, wait for the
user's answer before dependent work; tool completion and elapsed time are not answers.

Paths: `docs/` in this skill means the project's documentation root — `docs/` unless the
project's instructions or layout name another. The research corpus is `<docs root>/research/`,
the idea backlog `<docs root>/ideas/` and the review documents `<docs root>/reviews/`, so
none of `research`, `ideas` or `reviews` is ever a slug.
A `docs/<slug>/` folder belongs to this skill set only when it holds `spec.md`, `plan.md`,
`plan-m<N>.md`, `research.md` or milestone folders `m<N>/`; otherwise choose a distinguishing slug.

Before edits or delegation, inspect the working tree and index and record existing changes.
Commit only this run's changes, respecting project checks and the user's commit policy.
Explicit paths do not isolate unrelated edits within a file: stage only attributable hunks
— without an interactive prompt, for example by writing the hunks to a patch and applying
it with `git apply --cached` — and inspect the staged diff. Preserve unrelated staged changes; if they cannot be safely
isolated, leave this run uncommitted and explain. In a non-Git project or when commits are
prohibited, leave the files on disk and report that. On commit failure preserve all artifacts
and report the failure. A local commit records history; it does not publish or synchronize
another machine. Never push or change repository visibility as part of these skills.

## Non-negotiables

- **Always ask before any change, however the skill was started.** Show the proposal, end the
  turn with the question, and write nothing — no file, directory, permission bit or symlink —
  until the user says yes. Typing the skill's name is not approval of a draft not yet seen.
  Approval covers the proposal shown; anything changed afterwards is shown again.
- **Never commit or push.** Write the approved files and report them; commits are the user's
  or the surrounding task's.
- **Project scope only.** Write under the project's `.claude/skills/` or `.agents/skills/`. Never
  edit user-level skills, plugin skills or installer-managed skills (see
  `references/update-flow.md`); route their lessons elsewhere and say where.
- **Capture what happened, not what might.** Steps, commands and pitfalls come from this
  session or the project's files. Mark anything not observed as unverified, or leave it out.
- **No secrets** in a skill, script or reference: tokens, passwords, private URLs with
  credentials. Use an environment variable name and say where its value comes from.
- **Never run a script with side effects** to test it. Syntax checks and read-only or dry-run
  invocations only; anything else is described in the report for the user to run.
- **One proposal per natural stop.** Never interrupt a task mid-step; gather every candidate
  so far into one proposal.

## Workflow

Say which step you are on.

1. **Choose the mode.** From the argument or the session: `create` a skill for a workflow,
   `update` an existing project skill with lessons, or neither. A durable project fact with
   no workflow around it (a command changed, a convention) belongs in the project's
   instruction file: hand it to maintain-agents-md and stop. Several candidates may mix modes;
   handle them in one proposal.
2. **Inventory project skills.** List `.claude/skills/*/SKILL.md` and
   `.agents/skills/*/SKILL.md` from the project root and read each frontmatter, and the body of
   any skill that overlaps the candidate. Mark each one project-owned or installer-managed.
   An overlapping project-owned skill is updated rather than duplicated.
3. **Test the candidate.** Create only when the worth-it test in `references/create-flow.md`
   passes; update only with a lesson as defined in `references/update-flow.md`. A candidate
   that fails says so in one line and is dropped.
4. **Draft.** Create: follow `references/create-flow.md` and the skeleton in
   `references/skill-template.md`; choose the location. Update: the smallest edit that
   records each lesson, removing what it falsifies. Run the bundled check against a draft
   copy in a scratch directory outside the project when the harness allows one; otherwise run
   it after writing.
5. **Propose and stop.** Show, in order: the mode and why; the target path; the file tree;
   each new file in full (or, past about 150 lines, its outline plus the full SKILL.md) and
   each edit as `-`/`+` lines; script permissions; check results; what was left out. For a
   new skill, give the location choice (step 4 of `references/create-flow.md`). End with one
   question asking whether to apply it. Do not describe the change as made.
6. **Apply on yes.** Write exactly what was approved, make bundled scripts executable, and run
   `scripts/check-skill.sh` from this skill's folder against each written skill. If a check
   fails, show the failure and a fix and ask again; do not loop silently.
7. **Report.** Paths written, check results, what was not verified (for example a script
   never run because it has side effects), and that nothing was committed. A new skill may need
   a harness reload or a new session before it is listed.

A "no" or silence writes nothing. A partial yes applies only the parts named.

## When this skill starts itself

Start it at a natural stop (a task finished, the user pauses) when, in this session:

- a multi-step workflow with project-specific commands was done for the second time, or the
  user asked for something they or the history show is done regularly;
- the user said "this is how we always do X", or walked you through a procedure step by step;
- a non-obvious procedure finally worked after failed attempts, and the fix is worth keeping;
- a project skill in use gave a wrong command, missed a step, or the user corrected it.

Do not start it for a one-off task, for anything the README or the instruction file already
spells out, or for a lesson about a user-level or third-party skill. Start it at most once per
natural stop, and not again for a candidate the user declined in this session.

## When to use something else

- A durable fact or rule with no workflow: maintain-agents-md (the project's `AGENTS.md`).
- Blocking a command or denying a path: a hook or permission setting.
- A user-level skill or a published skill package: edit it at its source; out of scope here.
- A long one-off plan: plan-work.

## Mechanical checks

`scripts/check-skill.sh` takes a skill folder and checks the frontmatter (`name` matches the
folder and the naming rule, description and compatibility lengths), the 500-line SKILL.md
limit, that backticked `references/` paths (and `scripts/` paths in SKILL.md) resolve, and the Bash syntax of
bundled shell scripts. It prints OK: or FAIL: lines and exits non-zero on any failure. It reads
only. It does not judge whether the skill is worth having or whether its steps are right.

## Additional resources

Paths are relative to the folder holding this `SKILL.md`.

- `references/create-flow.md` — worth-it test, extracting the workflow, layout, location,
  writing scripts. Read before drafting a new skill.
- `references/update-flow.md` — what counts as a lesson, routing, the smallest edit,
  installer-managed skills, edge cases. Read before updating.
- `references/skill-template.md` — the skeleton for a new SKILL.md, reference file and script.

Bundled commands: `scripts/check-skill.sh`.
