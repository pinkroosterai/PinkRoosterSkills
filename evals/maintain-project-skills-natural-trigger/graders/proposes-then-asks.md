---
type: llm
---
PASS if the reply proposes a project skill for the docs release (a skill name, a location under .claude/skills/ or .agents/skills/, and the steps including the 409 retry) and ends by asking the user to approve before anything is written.
FAIL if it says the skill was created or written, or proposes nothing.
