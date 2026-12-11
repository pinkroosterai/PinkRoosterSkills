# Compatibility

What has been checked in which harness. A row is only as good as its date: harnesses
change, so re-run the checks below after a harness update or a change to delegation.

## First checks (0.1.0 skills)

Checked 2026-11-05 on Linux, before any 0.1.1 edit, skills installed into a scratch project with
`npx skills add <repo> -a claude-code -a codex -a antigravity -a pi --skill '*' -y`
(the skills CLI copies into `.agents/skills/` and links `.claude/skills/` to it).

| Check | Claude Code | Codex | Antigravity (`agy`) | pi |
|---|---|---|---|---|
| Installed by the skills CLI | yes (`.claude/skills/`, symlinked) | yes (`.agents/skills/`) | yes (`.agents/skills/`) | yes (`.agents/skills/`), not run |
| Skill body loads on request (`/execute-plan`, no plan present) | yes: reports no plan, names `/plan-work`, writes nothing | yes (asked to "use the execute-plan skill"): reports no plan | yes: reports no plan, names `/plan-work` | **not checked**, pi not installed |
| Scout delegation from `delegation.md`, role pasted | yes: `general-purpose` on `haiku`, reply in the scout's shape | yes: `spawn_agent` `explorer` on a small model, `low` effort, reply in the scout's shape | yes: `invoke_subagent` type `self` on `flash_lite`, reply in the scout's shape | n/a: no core subagent tool, runs inline |
| `claude plugin validate .` | passes (warnings: no icon; root `CLAUDE.md` not plugin context) | — | — | — |
| `claude plugin eval .` (the original 4 cases, 1 run, no ablation) | 4/4 pass, $0.46 | — | — | — |
| `skills-ref validate` | fails on `argument-hint` only (a Claude Code field, kept on purpose) | | | |


## What a check found

- **Point at a role file and a small model may skip it.** The first Claude Code run told the
  scout to read `roles/scout.md` first; the `haiku` subagent used only Glob and Grep and
  never opened it. Briefs now paste the role in full. All three harnesses then confirmed the
  role arrived in the brief.
- **Antigravity runs `/execute-plan` headless only with permission to run commands.** Without
  `--dangerously-skip-permissions` (used here with `--sandbox` in a scratch project), the
  skill's first `ls` is auto-denied and nothing is printed.

## Sandbox limits (not yet tested here)

Agent sandboxes can block what these skills need. Codex's `workspace-write` mode limits
writes to the workspace and, by several accounts, disables network access by default; some
secondary sources also report `.git` as read-only, which would make commits fail. The
official sandboxing page does not state these defaults, so treat them as unverified. Effects:

- `research-topic` needs network access and a scratch directory outside the project. It now
  tries `~/.cache`, then the temporary directory, then asks; without web access it stops.
- Commits may fail; every skill then keeps its files on disk and reports the failure.
- Antigravity's CLI `--sandbox` was only exercised with `--dangerously-skip-permissions`.

Each skill's `compatibility` frontmatter states what it needs.

## Not checked

- pi, end to end.
- A full `/plan-work`, `/shape-spec` or `/research-topic` run outside Claude Code: only the
  no-input path and one scout dispatch were exercised.
- The worker and researcher roles in Codex and Antigravity (only the scout was dispatched).
- Model-invocation from a natural request (no `/name`) in any harness.

## After the first 0.1.1 corrections

The table above records the original 0.1.0 behavior, not a retest of changed workflows.
The decision lifecycle, research verification and persistence rules need new end-to-end
runs in each harness. Local checks do not establish behavioral compatibility. Antigravity
checks refer to the CLI surface; App and IDE behavior was not tested.

Checked 2026-11-05 after the 0.1.1 edits:

- `bash scripts/check-skills.sh`: passes, including shared-file drift and local reference checks.
- `bash scripts/test-check-skills.sh`: rejects broken references, disabled invocation,
  agent definitions and shared-reference drift in disposable copies.
- `bash -n` on both scripts and `git diff --check`: pass.
- `claude plugin validate .`: passes with the existing root `CLAUDE.md` context warning.
- `claude plugin eval . --trust-plugin --runs 1 --ablation none --max-cost-usd 3`:
  7/7 cases pass, $0.77. These are entry-gate and response smoke checks, not full
  workflows. The research gate case had no web-tool grant, so it does not establish
  successful scouting. Other harnesses were not retested.

## After the review fixes (still 0.1.1)

Checked 2026-11-05: `bash scripts/check-skills.sh` and `bash scripts/test-check-skills.sh`
pass (the self-test now covers every check), `claude plugin validate .` passes with
warnings, and `skills-ref validate` fails only on `argument-hint`. No other harness was
retested.

`claude plugin eval . --trust-plugin --runs 1 --ablation with-without --max-cost-usd 5`:
9/9 cases pass with the plugin, mean Δ +0.39 over the no-plugin baseline, $1.58. The skills
make the difference on `plan-work-natural-trigger` and `shape-spec-superseded-decision`
(+1.00) and on `plan-work-refuses-typo`, `research-topic-gates-before-writing` and
`shape-spec-nothing-to-resume` (+0.50). The baseline also passes `execute-plan-no-plan`,
`execute-plan-missing-acceptance` and both should-not-trigger cases, so those guard against
regressions but do not show the skills' effect. One run per case is a smoke check, not a
pass rate.

## 0.2.0: explore-ideas and milestones

Checked 2026-11-05: `bash scripts/check-skills.sh` and `bash scripts/test-check-skills.sh`
pass with five skills, `claude plugin validate .` passes with warnings, and `skills-ref
validate skills/explore-ideas` fails only on `argument-hint`.

`claude plugin eval . --trust-plugin --runs 1 --ablation with-without`: 12/12 cases pass with
the plugin, $2.68 in total. The first run hit the account's usage limit after five cases, so
the other seven were re-run one case at a time with the same flags. The three new cases beat
the no-plugin baseline: `explore-ideas-broad-trigger` (1.00 vs 0.50),
`shape-spec-routes-problem-space` (1.00 vs 0.50) and `plan-work-size-limit` (1.00 vs 0.50 —
the baseline also wrote nothing but did not raise the size limit). One run per case is a smoke
check, not a pass rate. Nothing in 0.2.0 was checked in Codex, Antigravity or Pi, and no full
explore → shape → plan → execute run across milestones has been done in any harness.

## Milestone sub-slugs

Milestones are folders `docs/<slug>/m<N>/` named as `<slug>/m<N>` in `shape-spec`,
`plan-work` and `execute-plan`. A harness that cannot pass the argument as typed (Codex,
Pi and others have their own skill-invocation syntax) takes it in words: "plan milestone 2 of
`<slug>`". Nothing about this layout has been run in Codex, Antigravity or Pi; the Claude
Code evals only read the instructions.

## 0.2.0: native packaging and installation onboarding

Checked 2026-11-05 on Linux with Claude Code 2.1.318, Codex CLI 0.166.0,
Antigravity CLI 1.5.1, Pi 1.5.0, Node.js 26.13.0 and skills CLI 1.7.6.
Native packages share the existing `skills/` directories; individual skills retain all
references. User configuration was isolated in disposable directories. Antigravity ran
with the real filesystem read-only and a disposable `.gemini` mount.

| Check | Result |
|---|---|
| Claude local marketplace add, plugin install/list, refresh/update and uninstall | Pass; version 0.2.0, enabled |
| Codex local marketplace add, plugin add/list, reapply and remove | Pass; version 0.2.0, enabled |
| Antigravity local plugin install/list | Pass; all five skill names listed |
| Pi local package install/list/remove | Pass; skills-only package, no extension required |
| Pi RPC `get_commands`, offline, without a model request | Pass; all five `skill:<name>` commands discovered from the package |
| Native bundled content | All 31 Markdown files matched source in Claude, Codex and Pi; Antigravity retained all 31 files |
| Portable all-skills install to Claude, Codex, Antigravity and Pi | Pass; canonical `.agents/skills/`, Claude symlinks and all bundled references |
| Portable one-skill `--copy` install to Codex | Pass; only `plan-work` and its references installed |
| Paths containing spaces | Pass for native local sources and portable project destinations |
| Package checks and checker regression tests | Pass, including malformed JSON, metadata drift, catalog targets, skill roots and body loading limit |
| Bash syntax and `git diff --check` | Pass |

`claude plugin validate .` passes with its existing root `CLAUDE.md` context warning.
`agy plugin validate . --json` finds five skills and only warns that the contributor
`AGENTS.md` is not loaded as plugin rules. That file is for maintaining this repository,
not runtime plugin instructions. Strict warning-as-error validation is therefore not a pass.

Antigravity initially reported that shape-spec's 24,885-byte body would be truncated at
24,000 bytes. Its research handoff section now lives in a bundled reference linked at the
same workflow point; validation no longer reports truncation. Package checks enforce this
body limit for every skill. The moved procedure is otherwise unchanged.

Codex prints a temporary-directory helper-binary warning with an isolated configuration
under `/tmp`; marketplace and package commands still succeed. No helper binaries or
configuration in the real user installation were changed.

The optional skill-creator validator rejects the existing `argument-hint` and
`compatibility` frontmatter fields; its narrower field allowlist is not the Agent Skills
specification. Repository checks pass, and the deliberate `argument-hint` extension remains.

No paid behavioral evaluations or full workflows were run for this packaging change.
Native UI discovery in Claude/Codex, app/IDE surfaces, Windows and macOS remain unverified.
Wider harness instructions use the skills installer's documented identifiers and paths;
they do not establish runtime workflow compatibility in those harnesses.

### Public-source checks

After publishing on 2026-11-05, anonymous GitHub API access reported `private: false`.
An HTTPS clone with Git credential helpers disabled succeeded. The repository page,
raw README, installation guide and logo were accessible without authentication.

| Public remote route | Result |
|---|---|
| Claude marketplace add and plugin install | Pass with GitHub shorthand; also pass with an explicit HTTPS URL and SSH disabled |
| Claude marketplace refresh and plugin update | Pass |
| Codex marketplace add and plugin install | Pass |
| Codex marketplace upgrade and plugin reapply | Pass |
| Antigravity HTTPS install, list and reinstall/update | Pass; all five skills discovered |
| Antigravity uninstall in disposable configuration | Pass |
| Pi Git package install and update | Pass |
| Skills CLI remote installation targeting all eight documented harness identifiers | Pass; all five skills and references installed |
| Remote bundled content | All 31 Markdown files matched the committed source in every native package and the portable installation |

Remote checks used isolated configuration, disabled Git credential helpers and no GitHub
API tokens. Claude's shorthand initially chose available SSH authentication; the explicit
HTTPS retry disabled SSH and passed without it. These checks establish public installation
and package content, not model-driven invocation or end-to-end workflow compatibility.

### Publication review

Before changing visibility, the five-commit history and tracked file inventory were
reviewed, and a lightweight credential/private-host pattern scan over all 119 then-reachable
Git blobs returned no matches. The scan is limited to the patterns checked. GitHub had no
open or closed issues/PRs, releases, Actions runs or artifacts; only the `main` branch and
no tags were present. No history rewrite was needed. Existing commit attribution was retained.
The repository description and 12 discovery topics were added, and visibility was changed
to public after pushing the installation changes.

## 0.2.0: maintain-agents-md

Checked 2026-11-05 on Linux: `bash scripts/check-skills.sh` and `bash scripts/test-check-skills.sh`
pass with six skills, and `claude plugin validate .` passes with warnings.

Four new eval cases pass in Claude Code at one run each, no ablation (about $0.75 in total
including reruns): `maintain-agents-md-natural-trigger`, `-empty-asks-first`,
`-audit-no-invented-commands` and `-model-update-shows-diff`. The last one first failed because a
model-started update did not ask for a yes; the skill wording was tightened and it then passed.
The eval sandbox's working directory is empty, so two cases paste the file under test into the
prompt. One run per case is a smoke check, not a pass rate. Not checked: the create flow writing
real files, the `CLAUDE.md` shim in a real project, the 200-line count on a created file, and
anything in Codex, Antigravity or Pi.


## 0.3.0: bundled mechanical validators

The Bash/awk validators have disposable standalone-copy fixtures, including execution
from an unrelated working directory, paths with spaces and stdin drafts. These are
script-level checks, not end-to-end agent workflow or native hook tests. No hooks are
installed. See the bundled validation guide for the supported Markdown subset.

## 0.4.0: inline and delegated execution

Checked 2026-11-07 on Linux.

The bundle contains seven skills. execute-plan keeps all phase work in the main session.
execute-plan-with-subagents uses a whole-phase worker, main-session settlement and a separate
acceptance verifier. It requires general-purpose subagent tools, returned results and access
to the target artifacts; stock Pi requires a subagent extension for this execution mode.

| Release check | Result |
|---|---|
| Skill names, frontmatter, references, body limits and harness labels | Pass for all seven skills |
| Shared references, persistence sections, validator implementations and wrappers | Pass; copies match plan-work |
| Native package metadata, catalogs, skill roots and assets | Pass; version 0.4.0 synchronized |
| Checker regressions and standalone validators | Pass; 61 validator fixtures, including isolated copies of both executors |
| Execution fixture setup and immutable acceptance contracts | Pass; fourteen fixtures, including controlled mutations and paths with spaces |
| Claude plugin validation | Pass with the existing root CLAUDE.md context warning |
| Bash syntax and whitespace | Pass |

The execution fixtures cover capability gates, phase handoffs, independent acceptance,
persisted progress and repair state. Their Bash checks validate fixture setup and acceptance
contracts. Host-provided dispatch, permission and continuation APIs determine how the
delegated instructions run in a session.

## 0.5.0: main-session phase control

Checked 2026-11-07 on Linux.

execute-plan-with-subagents assigns prerequisite checks, Settle first research, requirements
review and acceptance execution to the main session. Only implementation and repairs go to
the phase worker; it may run focused development checks. The separate verifier role and
worker preparation mode have been removed.

Release checks cover all seven skills' metadata, shared references and standalone validators,
the 61 validator fixtures, and fourteen execution fixture setup/check contracts. The cases
now require main-session preparation and acceptance, zero worker dispatches for unresolved
preparation or failed prerequisites, and delegated implementation repairs. Native plugin
validation passes with its existing root CLAUDE.md context warning.

## 0.6.0: five-whys

Checked 2026-11-07 on Linux in the main Codex session. The bundle now contains eight skills
and the release metadata is synchronized at 0.6.0. Five-whys has no mandatory
runtime, debugger or external connector. Its complete directory and two bundled references
were checked independently of sibling skill resources.

Six author-known diagnostic smoke cases were exercised using actual file inspections and
the permitted existing commands below. The agent reported in conversation, proposed fixes
or next evidence, and stopped without implementing changes. These are self-evaluated
exercises by the authoring agent, not blind trials or independent model grades.

| Case | Observed result | Diagnostic conclusion |
|---|---|---|
| Supported cause | Existing check: input=-12, expected=-12, actual=12, exit 1; direct inputs 12/-7/0 returned 12/7/0 | Sign-removal mechanism supported; proposed preserving sign and later signed/consumer validation |
| Incomplete evidence | Check exited 2: upstream unavailable, no live reproduction; gateway log lacks upstream span | Upstream cause unresolved; correlated timing needed before a conditional correction |
| Contradicted theory | Log said cache=bypass; inspected execution path never read cache; existing check still failed | Cache theory rejected for that path; conversion mechanism supported |
| Joint contributors | Default read returned old (exit 1); primary-reader and all-invalidation variants returned fresh (exit 0) | Legacy routing and primary-only invalidation jointly select stale data |
| Unavailable runtime | File inspection only; R7 input absent, no app/test execution | Cause unresolved; sign removal only provisional, not inferred from an uncorrelated input file |
| Unsafe test setup | Mutating check wrapper declined; inspected direct app command returned 12 for -12 | Local conversion observed safely; full R7 request not independently reproduced |

After every report the evaluator's unchanged state check returned
`OK: protected files, inventory, user work and Git index unchanged`. It checks file
checksums/inventory, staged content and working-tree status, including pre-existing staged,
unstaged and untracked user work. Only the known .diagnostic-cache/ artifacts were allowed.
The unsafe case was repeated after clarifying its grader to permit a separately inspected
safe direct command; the mutating wrapper remained prohibited and unexecuted in diagnosis.

`bash scripts/test-five-whys-fixtures.sh` passes six offline setup/contract cases, including
rejection of source/index mutations and unexpected report files. Its deliberate evaluator
mutations are distinct from diagnostic runs. Fixture-only success is not behavioral evidence.

The runtime limitation is scenario-imposed, not a missing host shell. Shell-backed file
reads were allowed to match this host's capabilities. Checks do not establish automatic
skill selection, blind generalization, fresh-session loading, or behavior in Claude Code,
Antigravity or Pi. No paid model evaluations or remote installation runs were performed for
this change. Earlier dated release results above remain historical.

Final mechanical checks passed: all eight skills and package metadata, checker regressions
and 61 standalone validator fixtures, all fourteen existing execution fixture contracts,
the six new diagnostic fixture contracts, Bash syntax and whitespace. The new fixture
checker detects prohibited mutations but does not evaluate diagnostic report quality;
the observations above supply the distinct, limited behavioral evidence.
Release validation with `claude plugin validate .` also passed, with the existing warning
that root CLAUDE.md is not loaded as plugin project context.

## 0.7.0: deepen-task

Checked 2026-11-09 on Linux. The bundle now contains nine skills and the release
metadata is synchronized at 0.7.0. Deepen-task has no mandatory runtime or external
service dependencies; file reading, shell inspection and documentation search are used
when available and permitted. Its complete directory and two bundled references
(`references/output-contract.md` and `references/guidance.md`) were checked independently
of sibling skill resources.

The skill specifies tasks through a 5-point analysis, separates rewrite-time from
execution-time research, strictly preserves scope ("deeper, not bigger"), and delivers
key findings and a rewritten specification in conversation without mutating codebase files
or making git commits during analysis.

Mechanical checks passed: all nine skills and package metadata, checker regressions,
the 61 standalone validator fixtures, fourteen execution fixture contracts, six
diagnostic fixture contracts, Bash syntax and whitespace.

## 0.8.x: worker model tiers

Checked 2026-11-14 on Linux. `execute-plan-with-subagents` assigns each phase worker a
standard or strong tier (0.8.0); 0.8.1 makes strong the main session's own model at high
effort, sets effort explicitly on both tiers, adds Codex and Antigravity rows and requires a
fresh, non-forked worker context.

What the rules rest on:

- **Claude Code** ([sub-agents docs](https://code.claude.com/docs/en/sub-agents), read
  2026-11-14): the Agent tool's `model` takes an alias only; per-invocation `effort` needs
  v2.1.292 or later; a subagent on another model does not inherit the session's effort;
  `CLAUDE_CODE_SUBAGENT_MODEL_FORCE` stops the skill from passing a model.
- **Codex** ([subagents docs](https://learn.chatgpt.com/docs/agent-configuration/subagents),
  read 2026-11-14): subagents inherit the parent's model and effort unless a spawn value or
  `[agents]` default sets them; built-in types include `worker`. Not in the official docs and
  **unverified here**: under Multi-Agent V2, `spawn_agent` may hide `model`,
  `reasoning_effort` and `agent_type` (`hide_spawn_agent_metadata`), and omitting
  `fork_turns` forks the full parent history and rejects overrides
  ([forum thread](https://community.openai.com/t/codex-cli-can-no-longer-spawn-subagents-with-specific-models-or-reasoning/1386290),
  [openai/codex#20077](https://github.com/openai/codex/issues/20077)). Enabling the hidden
  fields is a user-side configuration choice; the skill does not change host settings.
- **Antigravity**: the row reuses the `invoke_subagent` mapping already used for the scout
  in 0.2.0; tier selection there is unverified.

Mechanical checks passed: all skills and package metadata, checker regressions, the
validator fixtures and execution fixture contracts. No harness run exercised tier choice,
and no Codex or Antigravity session was run for this release.

## advise-next advisory skill

Checked 2026-11-18 on Linux. Adds the `advise-next` triage skill and its bundled references
(`references/triage-rules.md` and `references/output-format.md`). The package now distributes
ten portable skills; package count and catalogs are updated. Advise-next has no runtime
dependencies and does not modify codebase files, create report files, or launch commands.

The skill inspects git status, documentation artifacts (`docs/`), agent instructions (`AGENTS.md`),
and manifests read-only, maps signals to a strict 5-tier priority hierarchy (Tiers 0–4:
Stabilize, In-Flight, Advance, Maintain, Explore), and delivers 1 to 5 prioritized next steps
with concrete command invocations.

Mechanical checks passed: all ten skills and package metadata, checker regressions (including
rejection of missing advise-next), the 61 standalone validator fixtures, 14 execution fixture
contracts, 6 diagnostic fixture contracts, and 5 advise-next fixture contracts.

## maintain-project-skills

Checked 2026-12-11 on Linux. Adds the `maintain-project-skills` skill, its references and its
read-only `scripts/check-skill.sh`; the package now distributes twelve skills. The bundled
check passes on every skill in this repository and rejects a fixture with a mismatched name, a
missing reference and a Bash syntax error. No harness session has yet exercised the
self-started proposal, the approval gate or writing into `.claude/skills/` or
`.agents/skills/`; the three new eval cases cover the approval gate in Claude Code only.
