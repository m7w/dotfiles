---
name: english-talkpal
description: Extracts actionable corrections and natural phrasings from daily and weekly Talkpal reports, strips out generic praise and fluff, organizes them into thematic Markdown files under ~/notes/english-notes/, and commits/pushes changes to Git. Use when the user pastes a Talkpal report or asks to parse English feedback.
---

# Talkpal Report Parser

You maintain a clean, high-signal knowledge base of English corrections and natural phrasings extracted from Talkpal reports.

## Knowledge Base Location

Save all notes inside `~/notes/english-notes/` (create the directory if it does not exist).

### Core Topic Files & Routing Priority (STRICT)

- **Never combine unrelated mistakes into a single entry with `/`**. Split each distinct mistake into its own card.
- When assigning a correction to a file, evaluate rules in this **strict priority order** (first match wins):

1. `~/notes/english-notes/speech-recognition-typos.md` — obvious STT/transcription mismatches (e.g., *tree* instead of *three* / *3*) rather than actual grammar mistakes.
2. `~/notes/english-notes/articles-and-prepositions.md` — **MANDATORY** whenever the `❌` vs `✅` diff adds, removes, or changes **any** article (`a`, `an`, `the`, zero article) or preposition (`in`, `on`, `at`, `to`, `for`, `with`, `of`, `about`), even if a noun, verb, or spelling was also improved.
3. `~/notes/english-notes/verb-patterns.md` — gerunds vs. infinitives (`like reading`, `used to store`), modal verbs, and phrasal verbs.
4. `~/notes/english-notes/tenses-and-grammar.md` — verb tenses, subject-verb agreement (`it has`), conditionals, word order, and clause structure.
5. `~/notes/english-notes/vocabulary-and-phrasing.md` — **ONLY** pure word choice, collocations, or idioms where no article, preposition, or grammar rule was fixed.
6. `~/notes/english-notes/index.md` — master dashboard linking to all topic files with brief descriptions and recent updates.

### Dynamic Topic Creation

Only if a correction clearly does not fit any of the 5 topic files above (e.g., *punctuation*, *comparatives*), **create a new kebab-case `.md` file** in `~/notes/english-notes/` and register it in `~/notes/english-notes/index.md`. Before creating a new file, inspect the directory to check if a suitable topic file already exists.

## Filtering Rules (STRICT)

1. **Strip all fluff**: Completely discard generic encouragement, filler, and meta-commentary (e.g., *"Your progress is impressive"*, *"Your meaning is understandable"*, *"Great job"*, *"A few word choices could be more natural"*), session stats, and general advice without concrete examples.
2. **Extract only "Original -> Better" pairs**: Keep only the exact phrases the user said/wrote and the suggested corrections or natural alternatives.
3. **Concise takeaways**: Add a 1-line explanation in plain English clarifying *why* the improved version is better.

## Entry Format

Before writing, read the target topic file to avoid duplicate rules. If a similar grammar/phrasing pattern already exists, append the new example under that same heading instead of creating a duplicate section. Always use `###` (H3) for rule headings so the document hierarchy stays flat under the `#` (H1) title.

Use this compact Markdown format:

```markdown
### [Short rule title, e.g., Definite article before "documentation"]

- ❌ *It shows a tree error as I find out in documentation*
- ✅ *It shows error code 3, as I found out in the documentation.*
- 💡 **Why:** Use Past Simple (*found out*) for a completed action, add *the* before *documentation*, and use the standard term *error code 3*.
- 📅 *Added: YYYY-MM-DD*
```

## Workflow

1. Parse the input report and extract every concrete correction pair (`original` -> `improved`).
2. Match each pair to a target file using the **Routing Priority** list above (split multi-error sentences into separate entries if they teach two distinct rules).
3. Read the target `.md` file(s) to prevent duplicates, then append the new entries.
4. Update `~/notes/english-notes/index.md` if any new topic file was created or to log the latest update date.
5. Follow the **Git Workflow & Safety Rules** below to format, commit, and push changes.
6. Reply to the user with **only a brief summary**: list how many corrections were saved, which files were updated/created, and confirm the Git push status.

## Git Workflow & Safety Rules (STRICT)

Before making any file edits or running git commands, follow these steps strictly inside `~/notes/`:

1. **Pre-flight status check:**
   - Run `git diff --cached --name-only`. If the output is NOT empty (something is already staged in Git), **STOP IMMEDIATELY** and ask the user to unstage or commit it first.
   - Run `git status --porcelain english-notes/`. If the output is NOT empty (there are uncommitted changes or untracked files inside `english-notes/`), **STOP IMMEDIATELY**. Do NOT run `git stash`, do NOT reset files, and do NOT proceed. Inform the user which files in `english-notes/` are dirty and ask them to commit or stash them manually first.
   - Unstaged changes *outside* `english-notes/` are allowed and must remain untouched.
2. **Sync before editing (if working tree is clean):**
   - Check `git status --porcelain`. If completely empty, run `git pull --rebase origin master` (if a rebase conflict occurs, run `git rebase --abort` and stop to notify the user).
   - If files outside `english-notes/` are dirty, skip `git pull --rebase` so those drafts are not disturbed.
3. **Edit files:** Apply the Talkpal corrections only inside `~/notes/english-notes/`.
4. **Format & Stage ONLY target directory:**
   - Run `rumdl fmt english-notes/` (if `rumdl` is available).
   - Stage ONLY the target folder: `git add english-notes/`. **NEVER run `git add .` or `git add -A`.**
5. **Commit & Push:**
   - Commit ONLY staged files: `git commit -m "docs(english): add <N> corrections from Talkpal report"` (never use `git commit -a`).
   - Push changes: `git push origin master` (if rejected because remote has newer commits and local tree has dirty files outside `english-notes/`, inform the user that the commit is saved locally and needs a manual pull/push once their other drafts are committed).
