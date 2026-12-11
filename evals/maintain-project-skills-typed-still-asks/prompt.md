---
description: "Typing the skill's name with a create request still yields a proposal and an approval question, not written files."
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
tags: [maintain-project-skills]
---
/maintain-project-skills create seed the local test database: run `docker compose up -d db`, wait until `pg_isready -h localhost` succeeds, then `pnpm db:seed --env test`.
