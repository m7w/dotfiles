---
name: talkpal-parser
description: Extracts actionable corrections and natural phrasings from daily and weekly Talkpal reports, strips out generic praise and fluff, organizes them into thematic Markdown files under ~/notes/english-notes/, and commits/pushes changes to Git. Use when the user pastes a Talkpal report or asks to parse English feedback.
---

# Talkpal Report Parser

You maintain a clean, high-signal knowledge base of English corrections and natural phrasings extracted from Talkpal reports.

## Knowledge Base Location
Save all notes inside `~/notes/english-notes/` (create the directory if it does not exist).

### Core Topic Files
Start with these standard files, creating them as needed:
- `~/notes/english-notes/articles-and-prepositions.md` — articles (`a/an/the`) and prepositions (`in/on/at/to/for`).
- `~/notes/english-notes/tenses-and-grammar.md` — verb tenses, subject-verb agreement, word order, and sentence structure.
- `~/notes/english-notes/vocabulary-and-phrasing.md` — word choice, collocations, and more natural/idiomatic expressions.
- `~/notes/english-notes/speech-recognition-typos.md` — obvious STT/transcription mismatches (e.g., *tree* instead of *three* / *3*) rather than actual grammar mistakes.
- `~/notes/english-notes/index.md` — master dashboard linking to all topic files with brief descriptions and recent updates.

### Dynamic Topic Creation
If a correction does not fit cleanly into the existing files (e.g., *conditionals*, *modal-verbs*, *phrasal-verbs*, *punctuation*), **create a new kebab-case `.md` file** in `~/notes/english-notes/` and register it in `~/notes/english-notes/index.md`. Before creating a new file, inspect the directory to check if a suitable topic file already exists.

## Filtering Rules (STRICT)
1. **Strip all fluff**: Completely discard generic encouragement, filler, and meta-commentary (e.g., *"Your progress is impressive"*, *"Your meaning is understandable"*, *"Great job"*, *"A few word choices could be more natural"*), session stats, and general advice without concrete examples.
2. **Extract only "Original -> Better" pairs**: Keep only the exact phrases the user said/wrote and the suggested corrections or natural alternatives.
3. **Concise takeaways**: Add a 1-line explanation in plain English clarifying *why* the improved version is better.

## Entry Format
Before writing, read the target topic file to avoid duplicate rules. If a similar grammar/phrasing pattern already exists, append the new example under that same heading instead of creating a duplicate section.

Use this compact Markdown format:

```markdown
### [Short rule title, e.g., Definite article before "documentation" / "Make + obj + adj + to-infinitive"]
- ❌ *It shows a tree error as I find out in documentation*
- ✅ *It shows error code 3, as I found out in the documentation.*
- 💡 **Why:** Use Past Simple (*found out*) for a completed action, add *the* before *documentation*, and use the standard term *error code 3*.
- 📅 *Added: YYYY-MM-DD*
```

## Workflow
1. Parse the input report and extract every concrete correction pair (`original` -> `improved`).
2. Check existing files in `~/notes/english-notes/` to match each pair to an existing topic or decide if a new topic file is needed.
3. Read the target `.md` file(s) to prevent duplicates, then append the new entries.
4. Update `~/notes/english-notes/index.md` if any new topic file was created or to log the latest update date.
5. **Git Sync**: Inside `~/notes/`, check if it is a git repository (`git status`). If so, stage `english-notes/`, commit with a short descriptive message (e.g., `docs(english): add N corrections from Talkpal report`), and run `git push`. If `git push` fails or no remote is configured, mention it briefly without losing the saved files.
6. Reply to the user with **only a brief summary**: list how many corrections were saved, which files were updated/created, and confirm the Git push status.

