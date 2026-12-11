---
description: "After a workflow is described as recurring, the skill is selected through its description and proposes a project skill without writing it."
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
tags: [natural, maintain-project-skills, should-trigger]
---
That's the third time this month I've walked an agent through our docs release: run `pnpm docs:build`, check `dist/docs/sitemap.xml` exists, then `pnpm docs:publish --channel stable`, and if publish fails with a 409 wait a minute and retry once. Can we make sure agents in this project know how to do this next time without me explaining it?
