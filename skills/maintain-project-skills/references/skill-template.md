# Skill template

The skeleton for a new project skill. Replace every `<...>` and delete sections that would
stay empty.

## SKILL.md

```markdown
---
name: <verb-object, equals the folder name>
description: <What it does>. Use when <triggers, in the words a user would say>. Not for <near misses and the skill or tool to use instead>.
compatibility: <tools or access it needs, only if not obvious>
---

# <Title>

<One or two sentences: the outcome and when it is run.>

## Steps

1. <Imperative step.> Run `<exact command>`. Done when <observable check>.
2. ...

## Pitfalls

- <What went wrong before> → <what to do instead>.

## When not to use

- <Near miss> → <what to use>.

## Resources

- `references/<topic>.md` — <what it holds>; read when <condition>.
- `scripts/<task>.sh <args>` — <what it does>; <read-only | needs confirmation>.
```

## Reference file

```markdown
# <Topic>

<When to read this file, in one line.>

<Tables, long lists, troubleshooting. Add a Contents list past 100 lines.>
```

## Script

```bash
#!/usr/bin/env bash
# <What this does, in one line.> Usage: <task>.sh <args>
set -euo pipefail

usage() { echo "usage: ${0##*/} <args>" >&2; exit 2; }
[ "$#" -ge 1 ] || usage

here=$(cd -- "$(dirname -- "$0")" && pwd)
# <steps; fail with a message, never silently>
```
