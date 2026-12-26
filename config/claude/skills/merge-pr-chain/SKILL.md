---
name: merge-pr-chain
description: Merge a stacked PR chain one PR at a time — root first, leaf last. After each merge, waits for GitHub to update the next PR's base, checks if a rebase onto the new main is needed, rebases and force-pushes if so, then proceeds to the next PR.
origin: personal
---

# Merge PR Chain

Merge a stacked PR chain in dependency order — root PR first, leaf PR last. After each
merge, verifies the next PR is clean on top of the updated main before proceeding.

## When to Activate

- User says "merge the PR chain", "merge PRs 3111–3115", "land the stack"
- User provides a list of PR numbers that form a chain

## Inputs

| Input | Description | Default |
|---|---|---|
| PR numbers | Ordered or unordered list of PRs in the chain | required |
| `--strategy` | Merge strategy: `squash`, `merge`, or `rebase` | `squash` |
| `--auto` | Skip per-PR confirmation prompts | false |

## Workflow

### Step 1 — Discover and Validate the Chain

Fetch head/base for every PR in parallel:

```bash
gh pr view <N> --json number,title,headRefName,baseRefName,state,mergeable \
  --jq '{number, title, head: .headRefName, base: .baseRefName, state, mergeable}'
```

- Sort so root PR (base = `main`) comes first, leaf last.
- Abort if any PR is already `MERGED` or `CLOSED` — report which ones and stop.
- Abort if any PR is `CONFLICTED` (mergeable = false) — surface which PR and stop.

Print the resolved chain order for the user to confirm before touching anything:

```
Chain to merge (root → leaf):
  1. PR 3111  DP-2225-batch-file-name-search            (base: main)
  2. PR 3112  DP-2225-openapi-spec-update               (base: DP-2225-batch-file-name-search)
  3. PR 3113  DP-2225-filter-validation-cap-enforcement (base: DP-2225-openapi-spec-update)
  4. PR 3114  DP-2225-case-insensitive-in-nin           (base: DP-2225-filter-validation-cap-enforcement)
  5. PR 3115  DP-2225-openspec-archive                  (base: DP-2225-case-insensitive-in-nin)

Strategy: squash
Proceed? [y/N]
```

Wait for user confirmation before continuing.

### Step 2 — For Each PR (root → leaf)

Repeat the following sub-steps for each PR in order:

#### 2a — Confirm before merging (unless --auto)

Show a one-line summary and ask:

```
Merging PR 3111: "docs(DP-2225): add OpenSpec change for batch file name search"
Confirm merge? [y/N]
```

If the user says no, stop the entire chain — do not proceed to subsequent PRs.

#### 2b — Merge

```bash
gh pr merge <N> --squash --delete-branch
```

Adjust flag based on `--strategy`: `--squash`, `--merge`, or `--rebase`.
Always pass `--delete-branch` to clean up the merged branch.

If merge fails (e.g. CI not green, branch protection), stop immediately and report the
error. Do not continue to the next PR.

#### 2c — Fetch latest main

```bash
git fetch origin main
```

#### 2d — Check if next PR needs a rebase

Skip this step for the last PR in the chain (nothing follows it).

GitHub automatically updates the next PR's base to `main` after the merge. Check whether
the next PR's head branch is already on top of `origin/main`:

```bash
# Find the commit where next PR's branch diverged from main
git merge-base origin/main origin/<next-head-branch>

# Compare with current main tip
git rev-parse origin/main
```

If `merge-base == rev-parse origin/main` → branch is already on top of main, no rebase
needed.

If they differ → main has moved ahead; rebase is required.

#### 2e — Rebase next PR if needed

Use `--onto` to avoid replaying commits that are already in main. The "last shared commit" is the tip of the now-merged PR's branch before the merge (i.e., the commit just before the next PR's own work begins):

```bash
git checkout <next-head-branch>

# Find the last commit that was part of the just-merged PR (not the next PR's own work)
# This is the parent of the first commit unique to the next PR
last_merged_commit=$(git log --oneline origin/main..<next-head-branch> | tail -1 | awk '{print $1}')
parent_of_first=$(git rev-parse ${last_merged_commit}^)

# Rebase only the next PR's unique commits onto main
git rebase --onto origin/main ${parent_of_first}
git push --force-with-lease
```

A plain `git rebase origin/main` will cause add/add conflicts for every file the merged PR touched, because git tries to replay those commits on top of main where they already exist. `--onto` skips them entirely.

If the rebase has conflicts, stop and report:
- Which PR's branch conflicted
- Which commit caused the conflict
- Do NOT attempt auto-resolution — surface to the user

#### 2f — Proceed to next PR

Loop back to 2a for the next PR in the chain.

### Step 3 — Final Summary

After all PRs are merged, print a summary:

```
PR chain merged successfully.

  ✓ PR 3111  merged  (abc1234)
  ✓ PR 3112  merged  (def5678)  [rebased before merge]
  ✓ PR 3113  merged  (ghi9012)
  ✓ PR 3114  merged  (jkl3456)  [rebased before merge]
  ✓ PR 3115  merged  (mno7890)

All branches deleted. main is now at <tip-sha>.
```

## Key Rules

- **Always confirm chain order before merging anything** — show the full list and get
  explicit approval.
- **Never skip `--force-with-lease`** on rebase pushes.
- **Stop on any failure** — a failed merge, conflict, or CI block stops the entire chain;
  do not skip ahead to the next PR.
- **Root first, leaf last** — merging out of order produces incorrect diffs on GitHub.
- **Always fetch before checking rebase need** — stale local refs give wrong answers.
- **Rebase only the next PR, not the whole remaining chain** — each PR is rebased just
  before it is merged, using the freshest main at that moment.

## Example

User: `/merge-pr-chain 3111 3112 3113 3114 3115`

```bash
# Step 1 — discover and confirm order (shown to user, wait for y)

# PR 3111
gh pr merge 3111 --squash --delete-branch
git fetch origin main

# Check if 3112 needs rebase
git merge-base origin/main origin/DP-2225-openapi-spec-update
git rev-parse origin/main
# → differ → rebase needed
git checkout DP-2225-openapi-spec-update
git rebase origin/main
git push --force-with-lease

# PR 3112
gh pr merge 3112 --squash --delete-branch
git fetch origin main
# → check 3113, rebase if needed ...

# repeat for 3113, 3114, 3115
```
