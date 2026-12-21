---
description: Start a structured feature or fix workflow with branch setup and .pi/plan.md tracking
---

Start a structured workflow for: $@

Follow these steps strictly in order:

1. **Inspect & Clarify**
   - Check `git status` and current branch. If working tree is dirty, stop and ask how to proceed.
   - Read `AGENTS.md` and check `.pi/plan.md` (if it exists) to see any unfinished work or history.
   - Briefly explore only the relevant files needed to understand the scope.
   - If requirements or edge cases are ambiguous, ask concise clarifying questions before writing code.

2. **Plan & Document (`.pi/plan.md`)**
   - Create or update `.pi/plan.md` with:
     - **Feature**: concise title + proposed git branch name (`feature/<kebab-case>` or `fix/<kebab-case>`)
     - **Status**: `In Progress`
     - **Goal & Scope**: bullet points of what is included and excluded
     - **Plan**: small, verifiable checklist (`- [ ] ...`)
     - **Notes & Decisions**: architectural choices or constraints
     - Keep any previous `## Completed History` entries intact at the bottom.

3. **Confirm Before Coding**
   - Present the proposed branch name and `.pi/plan.md` checklist to me.
   - Wait for my confirmation before creating the git branch or modifying source files.

4. **Execution Rules (once confirmed)**
   - Create and switch to the approved branch (`git checkout -b ...`).
   - Implement step by step, updating checkboxes in `.pi/plan.md` as you go.
   - Run project lint/typecheck/tests after changes and fix any failures.
   - Do NOT run `git commit`, `git push`, or delete branches without my explicit approval.
