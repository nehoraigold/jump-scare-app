---
name: add-idea
description: Add one or more rough ideas to docs/IDEAS.md (the owner's inbox for the product manager) and merge the change straight to main.
argument-hint: <idea text>
disable-model-invocation: true
---

# Add an idea

Add the owner's idea(s) to `docs/IDEAS.md` and merge the change to `main`. The product-manager agent turns ideas into issues at its weekly grooming.

Idea(s): $ARGUMENTS

## Steps

1. **Get the idea.** If nothing was given above, ask for it in one short question. Several ideas in one message become several bullets.

2. **Write each bullet in the owner's words.** Fix only typos and make each one a single line. Don't expand an idea, add requirements, or turn it into a spec: that's the PM's job.

3. **Edit `docs/IDEAS.md` in a temporary worktree**, so the owner's current checkout and uncommitted work are never touched:
   ```bash
   branch="idea/$(date +%Y%m%d-%H%M%S)"
   dir="$(mktemp -d)"
   git fetch -q origin main
   git worktree add -q -b "$branch" "$dir" origin/main
   ```
   In `$dir/docs/IDEAS.md`, replace the empty placeholder line `-` if there is one, otherwise append. One `- ` bullet per idea, at the end of the list. Don't change any existing bullet.

4. **Commit, open the PR and merge it:**
   ```bash
   git -C "$dir" commit -qam "Add idea: <first idea, shortened to ~50 chars>"
   git -C "$dir" push -q -u origin "$branch"
   gh pr create --head "$branch" --base main --label no-agent-review \
     --title "Add idea: <same short text>" --body "Adds to the ideas inbox (\`docs/IDEAS.md\`)."
   gh pr merge "$branch" --squash --admin --delete-branch
   ```
   The `no-agent-review` label keeps the agent reviewers off a one-line doc change. `--admin` uses the owner's ruleset bypass: running this skill is the owner's approval.

5. **Clean up:** `git worktree remove "$dir"` and `git branch -D "$branch"`.

6. **Report in one line:** the bullet(s) added and the merged PR link. Mention that the PM picks ideas up at its Monday grooming. To start it now, the owner can run the **Agent schedule** workflow with role `product-manager`.

If the merge fails (for example, the bypass isn't set up), leave the PR open, give the owner its link and the error, and still clean up the worktree.
