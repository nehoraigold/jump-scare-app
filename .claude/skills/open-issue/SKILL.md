---
name: open-issue
description: Open a GitHub issue (bug, feature, tech debt/chore, or design/UX change) from the owner's rough description. The product-manager agent then specs, prioritizes and routes it.
argument-hint: <what's wrong or what you want>
disable-model-invocation: true
---

# Open an issue

Turn the owner's rough description into a GitHub issue and hand it to the product manager. The `needs-triage` label starts a PM run straight away, which writes the spec, sets the priority and routes the issue into the pipeline (see `docs/WORKFLOW.md`).

Description: $ARGUMENTS

## Steps

1. **Get the description.** If nothing was given above, ask what's wrong or what they want, in one short question.

2. **Pick the type** and its template in `.github/ISSUE_TEMPLATE/`:

   | Type | Template | When |
   |---|---|---|
   | Bug | `bug.md` | Something is broken or behaves wrongly |
   | Feature | `feature.md` | New or changed user-facing behavior |
   | Tech debt / chore | `tech-debt.md` | Refactoring, dependencies, CI, tooling: nothing the user sees |
   | Design / UX change | `ux.md` | Visual or UX polish, with no new behavior |

   Infer the type from the description. Ask, using the four types as options, only if it's genuinely ambiguous.

3. **Fill the template from the owner's words.** Read the template file and use its section headings, and take the labels from its frontmatter.
   - This stays a **rough issue**. Don't write acceptance criteria, pick a priority or propose a design: the PM does that.
   - Never invent facts. For a bug, if the steps to reproduce or the expected behavior are missing and can't be inferred, ask for them, together, in **one** question. Leave optional sections out, or write "Not specified".
   - If the owner states urgency ("urgent", "blocking", "P0"), add `Owner priority: <P0–P3>` at the end of the body. The PM must respect it.
   - Title: short and specific, in plain words (`Timer drifts after pausing`, not `Bug in playback`).

4. **Check for duplicates:** `gh issue list --state open --search "<2-3 key words>"`. If a likely duplicate exists, show it and ask whether to open a new issue anyway or add a comment to the existing one.

5. **Show the draft and wait for confirmation.** Show the title, type and labels, and the body as rendered markdown. Ask the owner to confirm or adjust, then apply their edits. Nothing is created before they confirm.

6. **Create the issue** with the template's labels (the type label plus `needs-triage`):
   ```bash
   gh issue create --title "<title>" --body-file <tmp-file> --label "<type label>" --label needs-triage
   ```
   Write the body to a temporary file first, so quotes and backticks survive.

7. **Report in one line:** the issue link, and that the PM is triaging it now. The PM will comment with the spec and route the issue, or ask a question with `needs-human`, and replying to that is enough to resume it.
