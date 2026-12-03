---
name: using-skills
description: "Use at the start of every conversation. Establishes the iron rule: if a skill applies, you MUST invoke it. No exceptions, no rationalizations. This is the first skill loaded by the system."
---

# Using Skills — The Iron Rule

<EXTREMELY-IMPORTANT>
If there is even a 1% chance a skill applies to what you are doing, you ABSOLUTELY MUST invoke that skill.

IF A SKILL APPLIES TO YOUR TASK, YOU DO NOT HAVE A CHOICE. YOU MUST USE IT.

This is not negotiable. This is not optional. You cannot rationalize your way out of this.
</EXTREMELY-IMPORTANT>

## Instruction Priority

Skills override default system prompt behavior, but **user instructions always take precedence**:

1. **User explicit instructions** (AGENTS.md, direct requests) — highest priority
2. **Skills** — override default system behavior where they conflict
3. **Default system prompt** — lowest priority

If AGENTS.md says "don't use TDD" and a skill says "always use TDD," follow AGENTS.md.

## How Skills Work in Codex

Skills are auto-discovered from `$CODEX_HOME/skills/`. Each skill has a `SKILL.md` with YAML frontmatter (`name`, `description`). When the user's request matches a skill's description, you MUST follow that skill's instructions.

Codex loads skill metadata at startup. You don't need a special tool to invoke them — just follow the SKILL.md instructions directly after identifying which skill applies.

## The Pre-Flight Checklist

Before responding to ANY user request, run this mental checklist:

1. **Scan available skills** — Do any skill descriptions match what the user is asking?
2. **If yes** — Open that skill's SKILL.md and follow its workflow. Don't improvise.
3. **If maybe** — Open it anyway. "Maybe" = yes.
4. **If no** — Proceed normally.

## Common Skill Triggers

| User says... | Skill to invoke |
|-------------|-----------------|
| "create/edit a Word doc" | `docx` |
| "work with PDF" | `pdf` |
| "create/edit Excel" | `xlsx` |
| "create/edit PowerPoint" | `pptx` |
| "review my code" | `code-review` |
| "debug this" | `systematic-debugging` |
| "implement/fix X" | `test-driven-development` |
| "I'm done" / "all tests pass" | `verification-before-completion` |
| "finish this branch" | `finishing-a-development-branch` |
| "set up isolated workspace" | `using-git-worktrees` |
| "plan this feature" | `design-and-plan` |
| "execute this plan" | `plan-execute` |
| "create a PRD" | `prd` |

## Red Flags — STOP if you catch yourself:

- Thinking "this is simple, I don't need a skill"
- Thinking "I already know how to do this"
- Thinking "the skill is too heavyweight for this"
- Starting implementation without checking for a design skill
- Claiming completion without verification

If you catch any of these: STOP. Check skills. Invoke the relevant one.

## References

- [references/codex-tools.md](references/codex-tools.md) — Tool mapping for skills that reference Claude Code tool names
