# Update a project skill

Read before editing an existing project skill with what this session learned.

## Contents

- [What counts as a lesson](#what-counts-as-a-lesson)
- [Routing](#routing)
- [Ownership](#ownership)
- [The edit](#the-edit)
- [Edge cases](#edge-cases)

## What counts as a lesson

A lesson is something a future run of the skill would get wrong without it, observed in this
session:

- a command in the skill failed, changed or needed another flag;
- a step was missing, out of order or no longer needed;
- the user corrected how the skill did something;
- an edge case or failure mode came up and has a known handling;
- a reference or script in the skill is stale (a moved file, a renamed target).

Not a lesson: a one-off choice for this task, a guess not tried, or a style preference the
user did not state.

## Routing

| The lesson is about | It goes to |
|---|---|
| How a workflow a project skill covers is done | That skill (this flow) |
| A project fact or rule outside any workflow | The instruction file, via maintain-agents-md |
| A workflow no skill covers yet | A new skill (`references/create-flow.md`) |
| A rule that must always hold | A hook or permission setting; mention it, do not write it |
| A user-level, plugin or installer-managed skill | Report it; suggest editing at the source |

## Ownership

Edit only project-owned skills. A skill is **installer-managed**, and never edited here, when:

- its folder, or a parent, is a symlink into a store outside the project's own skill folder
  (a `.claude/skills/<name>` link into the project's `.agents/skills/` is project-owned);
- it is listed in a skills lock or manifest file in the project (for example one an
  installer such as `npx skills` writes), or in `.gitignore` as installed content;
- its frontmatter or README names an upstream package or repository it was copied from.

When unsure, ask in the proposal instead of editing. For a managed skill, offer to record the
lesson in the instruction file or as a note for its maintainer.

## The edit

1. Read the whole skill: SKILL.md, the references it names and its scripts.
2. For each lesson, make the smallest edit that records it where a future run will read it:
   the step itself, not an appendix. Remove or correct what the lesson makes false. Skip it
   if the skill already says it.
3. Keep SKILL.md under 500 lines; move detail to a reference when needed.
4. A changed script gets the same checks as a new one (`references/create-flow.md`).
5. Show every change as `-`/`+` lines, grouped per file, with the reason for each, and wait
   for approval.

## Edge cases

- **The same skill in two directories with different content:** report the split, ask which
  is canonical, and propose the merge; overwrite nothing first.
- **A lesson that contradicts what the user wrote in the skill:** show both and ask; never
  silently override the user's line.
- **The skill grew past its purpose:** propose splitting it, as a separate yes.
- **A declined proposal:** write nothing, and do not propose the same change again this session.
