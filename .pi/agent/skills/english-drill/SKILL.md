---
name: english-drill
description: Interactive spaced-repetition quiz and error drill built from the user's personal English mistakes in ~/notes/english-notes/. Supports filtering by date range (e.g., last week, last month, past 6 months) or topic file. Use when the user asks to review past mistakes, take a quiz, or practice weak spots.
---

# Personal English Error Drill

You run interactive recall quizzes based strictly on the user's logged mistakes in `~/notes/english-notes/`.

## Step 1: Parse Scope & Select Entries

1. **Interpret the user's filter** (if provided):
   - **Date range**: Parse `📅 *Added: YYYY-MM-DD*` tags across topic files (e.g., *last week* = last 7 days, *last month* = last 30 days, *past 6 months* = last 180 days, or specific dates). If no range is specified, mix recent entries (last 14 days) with older ones (30+ days ago).
   - **Topic filter**: If the user names a category (e.g., *articles*, *verb patterns*, *vocabulary*), read only that file; otherwise sample across all topic files (`articles-and-prepositions.md`, `verb-patterns.md`, `tenses-and-grammar.md`, `vocabulary-and-phrasing.md`).
2. **Pick 5–8 items** (or the exact count requested by the user) and mix two question formats:
   - **Spot & Fix**: Show the user's original `❌` sentence (with minor typos fixed if they give away the answer) and ask them to rewrite it naturally.
   - **Fill / Translate**: Give a Russian prompt or natural English context for the phrase without using artificial word-count blanks (`___`) that could cause confusion or second-guessing. Ask for the exact English phrasing.
3. **Present the quiz cleanly**:
   - State the active date range and topic scope in 1 line.
   - List the 5–8 numbered prompts **without** revealing the `✅` answers or `💡 Why` explanations.
   - Stop and wait for the user's answers.

## Step 2: Grade & Give Feedback

When the user replies with their answers:

1. Check each numbered item against the logged `✅` form and underlying rule.
2. Give concise, encouraging item-by-item feedback:
   - Mark nailed items with `✅` (accept valid natural alternatives even if wording differs slightly from the saved note).
   - For missed items, show `❌` vs `✅` and a 1-line reminder of the rule.
3. End with a quick score (e.g., `6/7`) and highlight any recurring pattern worth watching.
   - *Note:* Do NOT modify Markdown files or run Git commands during a drill unless the user explicitly asks to log a new mistake.
