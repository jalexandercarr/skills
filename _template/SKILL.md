---
name: my-skill
description: One or two sentences saying what this skill does AND when an agent should use it. Include the words a user would actually say (e.g. "Use when the user asks to X, Y, or mentions Z"). Max 1024 characters.
---

# My Skill

<!--
Template usage:
  1. cp -r _template skills/<your-skill-name>
  2. Set `name` above to <your-skill-name> (lowercase, digits, hyphens; must match the folder name).
  3. Rewrite `description` — it is the ONLY part agents see before deciding to load the skill.
  4. Replace this body. Delete references/ or scripts/ if unused.
  5. Run ./scripts/validate.sh
Remove this comment when done.
-->

Brief statement of the goal this skill accomplishes.

## When to use

- Situation A
- Situation B

## Steps

1. First thing the agent should do.
2. Next thing. Run `scripts/example.sh <arg>` if a deterministic step is needed.
3. Verify the result by ...

## Guidelines

- Constraint or convention the agent must follow.
- Common mistake to avoid.

## References

Load these only when needed — they are not read automatically:

- [references/REFERENCE.md](references/REFERENCE.md) — detailed background, edge cases, examples.
