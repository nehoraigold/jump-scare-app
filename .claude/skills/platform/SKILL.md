---
name: platform
description: Run the platform engineer locally. Applies changes to .github/ and .claude/ for issues labeled needs-platform, and addresses review feedback on PRs labeled platform, using the owner's GitHub credentials.
argument-hint: "[issue or PR number]"
disable-model-invocation: true
---

# Platform engineer run

Act as the **platform-engineer**. Read `.claude/agents/platform-engineer.md` first and follow it, especially "Guardrails you must keep".

Target: $ARGUMENTS (if empty, process the whole queue).

## 1. Find the work

```bash
gh issue list --state open --label needs-platform --json number,title
gh pr list --state open --label platform --label changes-requested --json number,title,headRefName
```

If a number was given, handle only that issue or PR. If there's no work, say so in one line and stop. When running on a loop, stay quiet when there's nothing to do.

Handle items one at a time, PRs with feedback first, then issues from highest to lowest priority.

## 2. Work in a temporary worktree

Never touch the owner's checkout:

```bash
git fetch -q origin
dir="$(mktemp -d)"
git worktree add -q -B "<branch>" "$dir" "<start>"
```

- **Issue:** if the developer's branch exists (`git branch -r --list "origin/claude/<N>-*"`), `<branch>` is that branch and `<start>` is `origin/<branch>`. Otherwise `<branch>` is `platform/<N>-<slug>` and `<start>` is `origin/main`.
- **PR with feedback:** `<branch>` is the PR's head branch and `<start>` is `origin/<branch>`.

## 3. Make the change

- **Issue:** read the issue body, the tech plan, the test plan and every comment. Apply the developer's patch if there is one (`git apply`). Otherwise implement the platform part of the tech plan. Change only what the plan needs.
- **PR feedback:** fix every blocking item in the latest `Changes requested` comments. Reply to each comment with what changed, then remove `changes-requested`.

Verify as described in your role file, then commit with an imperative message that references the issue (for example `Pin Flutter in CI via shared setup action (#13)`).

## 4. Push and open the PR

```bash
git -C "$dir" push -q origin "<branch>"
gh pr list --head "<branch>" --state open --json number   # reuse an existing PR if there is one
gh pr create --head "<branch>" --base main --label platform --title "<title>" --body-file <tmp-file>
```

- The PR body includes `Closes #N`, a summary, and a **Guardrails** line: either "unchanged" or each guardrail change the owner confirmed.
- If the PR changes anything under `.github/workflows/`, add a line to the body: **"Agent reviewers can't run on this PR: `claude-code-action` skips PRs that change its workflows until they're on `main`. Please review it yourself."** Their checks will show green without a review.
- **Don't** add `no-agent-review`: QA and the architect review platform PRs. The `platform` label lets them do that and keeps the developer off the PR.
- On the issue, remove `needs-platform`, leave `in-progress` until the PR merges, and comment `**[Platform] Applied**` with the PR link.

## 5. Clean up and report

`git worktree remove --force "$dir"` and `git branch -D "<branch>"` (the local copy only). Then report one line per item: the issue or PR, what changed, and the PR link.

Never merge. The owner merges.
