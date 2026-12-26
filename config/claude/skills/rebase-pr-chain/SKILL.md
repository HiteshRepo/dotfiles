---
name: rebase-pr-chain
description: Rebase a stacked PR chain so each branch is up-to-date with its base. Resolves the chain order automatically from GitHub, fetches origin before each rebase, and force-pushes with lease.
origin: personal
---

# Rebase PR Chain

Rebase a stacked PR chain in dependency order — root PR first, leaf PR last — so each branch sits cleanly on top of its updated base.

## When to Activate

- User says "rebase the PR chain", "rebase PRs 3111–3115", "update the stack"
- User provides one or more PR numbers that form a chain

## Workflow

### Step 1 — Discover the Chain

If the user supplies a list of PR numbers, use them directly. Otherwise, infer the chain from a single PR by walking the `baseRefName` upward until the base is `main` (or another trunk branch).

For each PR, fetch head and base:

```bash
gh pr view <PR_NUMBER> --json headRefName,baseRefName --jq '{head: .headRefName, base: .baseRefName}'
```

Sort the PRs so the root (base = main/trunk) comes first, leaf last. This is the rebase order.

### Step 2 — Fetch Origin

Always fetch before rebasing to ensure local refs are current:

```bash
git fetch origin main <branch1> <branch2> ...
```

Fetch all branches involved in the chain in one call.

### Step 3 — Rebase Each PR in Order

For each PR (root → leaf):

1. Check out the PR's head branch:
   ```bash
   git checkout <headRefName>
   ```

2. Rebase onto the updated base:
   ```bash
   git rebase origin/<baseRefName>
   ```

3. If the rebase succeeds, force-push:
   ```bash
   git push --force-with-lease
   ```

4. If there are conflicts, stop and report which branch conflicted and on which commit. Do NOT auto-resolve — ask the user.

### Step 4 — Report

After all rebases, summarise:

```
✓ PR 3111  DP-2225-batch-file-name-search            → rebased onto origin/main         (abc1234)
✓ PR 3112  DP-2225-openapi-spec-update               → rebased onto DP-2225-batch-...   (def5678)
✓ PR 3113  DP-2225-filter-validation-cap-enforcement → rebased onto DP-2225-openapi-... (ghi9012)
✓ PR 3114  DP-2225-case-insensitive-in-nin           → rebased onto DP-2225-filter-...  (jkl3456)
✓ PR 3115  DP-2225-openspec-archive                  → rebased onto DP-2225-case-...    (mno7890)
```

## Key Rules

- **Always `git fetch origin` before rebasing** — never rebase onto a stale local ref.
- **Never skip `--force-with-lease`** — it protects against overwriting someone else's push.
- **Stop on conflict** — do not attempt auto-resolution; surface the conflict to the user.
- **Root PR first** — rebasing a child before its parent is rebased produces the wrong base.
- **Use `origin/<base>` in the rebase command** — not the local branch name, which may be stale.

## Example

User: "rebase the PR chain for 3111 3112 3113 3114 3115"

```bash
# Step 1 — discover (or confirm) order: 3111 → 3112 → 3113 → 3114 → 3115

# Step 2 — fetch all
git fetch origin main DP-2225-batch-file-name-search DP-2225-openapi-spec-update \
  DP-2225-filter-validation-cap-enforcement DP-2225-case-insensitive-in-nin DP-2225-openspec-archive

# Step 3 — rebase in order
git checkout DP-2225-batch-file-name-search && git rebase origin/main && git push --force-with-lease
git checkout DP-2225-openapi-spec-update    && git rebase origin/DP-2225-batch-file-name-search && git push --force-with-lease
git checkout DP-2225-filter-validation-cap-enforcement && git rebase origin/DP-2225-openapi-spec-update && git push --force-with-lease
git checkout DP-2225-case-insensitive-in-nin && git rebase origin/DP-2225-filter-validation-cap-enforcement && git push --force-with-lease
git checkout DP-2225-openspec-archive        && git rebase origin/DP-2225-case-insensitive-in-nin && git push --force-with-lease
```
