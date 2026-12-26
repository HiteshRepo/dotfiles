---
name: address-pr-comments
description: Structured workflow for fetching, evaluating, and addressing GitHub PR review comments. Covers validity analysis, proposing changes, applying fixes, linting/testing, and commit+push.
origin: personal
---

# Addressing PR Review Comments

A repeatable workflow for handling GitHub PR review comments efficiently and correctly.

## When to Activate

- User shares one or more PR comment URLs (e.g. `https://github.com/.../pull/NNN#discussion_rXXX`)
- User says "address PR comments", "fix review comments", "respond to PR feedback"

## Workflow

### Step 1 — Fetch All Comments in Parallel

Extract the comment IDs from the URLs and fetch them all in one `gh api` call:

```bash
gh api repos/OWNER/REPO/pulls/NNN/comments \
  --jq '.[] | select(.id == ID1 or .id == ID2 or .id == ID3) | {id, path, line, body, diff_hunk}'
```

Note: The comment ID is the number after `#discussion_r` in the URL.

### Step 2 — Read Affected Files

Read the files referenced by `path` in the comment responses. Do this in parallel with any other independent reads.

### Step 3 — Classify Each Comment

For each comment, determine:

| Classification | Description | Action |
|---|---|---|
| **Valid — code change needed** | The reviewer identified a real issue | Fix the code |
| **Valid — comment/doc clarification needed** | Correct code, confusing explanation | Update the comment/docstring |
| **Nit / acknowledgment** | Reviewer is noting complexity or flagging for future tuning, not requesting a change | No code change; note that it's acknowledged |
| **Invalid / already handled** | The concern doesn't apply given the actual code | Explain why no change is needed |

Always check the current state of the file before classifying — the PR diff may not reflect the latest state on the branch.

### Step 4 — Present Analysis and Proposed Changes

Present a clear summary before touching any code:

```
**Comment r<ID>** — <Valid / Nit / Invalid>
Reviewer concern: <one-sentence summary>
Assessment: <why it is or isn't valid>
Proposed fix: <what will change, or "no change needed">
Reply: <draft reply to post on GitHub>
```

Include a draft GitHub reply for every comment:
- **Valid (code change):** "Done — <one sentence describing what changed>."
- **Valid (clarification):** "Updated the comment to clarify <what>. <Brief explanation of the correct behaviour>."
- **Nit / acknowledgment:** "Agreed — <acknowledge the complexity>. We'll tune <X> if we encounter edge cases."
- **Invalid / already handled:** "<Explain why the concern doesn't apply, referencing the specific code or mapping>."

**Wait for user approval before applying changes or posting replies.**

### Step 5 — Apply Fixes

Apply only the approved changes. Prefer the Edit tool over Write for targeted edits.

### Step 6 — Post GitHub Replies

After fixes are applied (or confirmed not needed), post the approved reply to each comment:

```bash
gh api repos/OWNER/REPO/pulls/NNN/comments \
  --method POST \
  --field body="<reply text>" \
  --field in_reply_to=<comment_id>
```

Post replies for all comment classifications — including nits and invalid ones — so the reviewer sees every thread resolved.

### Step 7 — Lint, Type-check, and Test

Run the stack-appropriate checks after every change:

**Python (uv):**
```bash
~/.local/bin/uv run ruff check <file> && \
~/.local/bin/uv run ruff format --check <file> && \
~/.local/bin/uv run mypy <file>

~/.local/bin/uv run pytest tests/unit/ -x -q
```

**Go:**
```bash
make lint-golang DIR=<service-dir>
make run-services-tests
```

All checks must pass before committing.

### Step 7 — Commit

Stage only the changed files (never `git add -A`). Provide the `git add` command and commit message to the user — **do not commit or push automatically** unless the user explicitly asks.

Commit message format (`fix:` for bug/correctness, `refactor:` for non-functional cleanup):
```
fix: <concise description of what was addressed>
```

If the user says "commit and push", run both:
```bash
git add <files>
git commit -m "..."
git push
```

## Key Rules

- **Never apply changes without user approval** after the analysis step.
- **Never use `git add -A`** — stage specific files only.
- **One commit per PR comment batch** unless the changes are logically unrelated.
- **Always post a reply** for every comment — including nits and invalid ones — so no thread is left unresolved.
- **Draft replies before posting** — include them in the Step 4 analysis and get user approval first.
- **Check the current file state**, not just the diff hunk — the branch may have evolved since the comment was posted.

## Example Comment Patterns

### Defensive error handling request
> "Could you add try/except to ensure this won't cause unexpected failures?"

→ Valid. Wrap the function body in `try/except Exception` with a safe fallback return value. Document the fallback in the docstring.

### Confusing comment / misleading wording
> "Not sure I understand this comment — the old code also used `error_message`..."

→ Valid — comment clarification needed. Rewrite the comment to be unambiguous. No logic change required.

### Complexity acknowledgment
> "These regexes are a bit confusing without real examples, but let's try it."

→ Nit / acknowledgment. No change needed. The reviewer is noting complexity and deferring tuning, not requesting a fix.
