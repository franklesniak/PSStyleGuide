---
description: Explain how to invoke the project review-loop skill from the intended checkout
disable-model-invocation: true
---

<!-- markdownlint-disable MD013 -->

# Legacy pull-request review command

## Metadata

- **Status:** Deprecated
- **Owner:** Repository maintainer (@franklesniak)
- **Last Updated:** 2026-11-30
- **Scope:** This legacy notice admits no pull request. The project skill at `.claude/skills/review-loop/SKILL.md` is the manual review-loop command governed by the repository-prefix rule.
- **Related:** [Claude Code instructions](../../CLAUDE.md)

## Migration notice

Ignore any argument, including text appended by the client. Reply with this message and stop. Do not run commands, use tools, inspect a target, follow the skill link, forward the request, dispatch a skill, start a review, or write anything.

> This legacy command is retired. Open the intended checkout as the primary project in a Claude Code client that supports project skills. Start a new session there and manually invoke `/review-loop <pull-request-url>` to use the [project review-loop skill](../skills/review-loop/SKILL.md).
