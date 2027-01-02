---
name: worktree-cleanup
description: >-
  Use when a session goal is reached and the related merge request is closed or
  merged: prompt the user to remove the local git worktree so the development
  environment stays clean. Covers safe worktree removal, pruning stale entries,
  and handling uncommitted changes or unmerged branches.
---

# Worktree Cleanup

Use this skill at the end of a work session, when the session's goal has been
reached and the merge request for the work done has been closed or merged.

## When to use

- A session goal was completed and its merge request is closed/merged.
- The current working directory is a git worktree created for that work.
- `git worktree list` shows stale worktrees from previous sessions.

## When not to use

- The merge request is still open or under review: keep the worktree.
- The worktree contains uncommitted work that has not been pushed or merged.
- The user explicitly wants to keep the worktree for follow-up work.

## Workflow

1. Confirm the session goal is complete and the related MR is closed/merged.
2. Identify the current worktree:

   ```bash
   git worktree list
   ```

3. Check for uncommitted changes in the worktree before removing it:

   ```bash
   git -C <worktree-path> status --porcelain
   ```

   If there are uncommitted changes, stop and ask the user how to proceed
   (commit, stash, or discard) before removing anything.

4. Check that all commits on the worktree branch are already merged into the
   target branch (e.g. `main` or its remote counterpart):

   ```bash
   git -C <worktree-path> log --oneline origin/<target-branch>..HEAD
   ```

   If this prints any commit, the branch has commits NOT yet merged into the
   target branch. In that case:

   - Show a clear **warning** listing the unmerged commits.
   - Ask for a **first confirmation** that the user really wants to proceed
     despite unmerged commits.
   - Ask for a **second, separate confirmation** (double confirmation) before
     removing the worktree, explicitly restating that unmerged commits will
     be lost locally.

   Do not proceed to removal without both confirmations.

5. Prompt the user to remove the local worktree:

   ```bash
   git worktree remove <worktree-path>
   ```

   If the worktree is dirty and removal is refused, only force it
   (`--force`) after explicit user confirmation.

6. Prune stale worktree entries and delete the merged local branch if the
   user agrees:

   ```bash
   git worktree prune
   git branch -d <branch-name>
   ```

7. Verify the environment is clean:

   ```bash
   git worktree list
   ```

   Only the main working copy should remain (plus any worktree the user
   intentionally kept).

## Rules

- Always ask before deleting a worktree; never remove one silently.
- If the worktree branch has commits not yet merged into the target branch,
  show a warning with the list of unmerged commits and require a double
  confirmation (two separate confirmations) before removing the worktree.
- Never use `--force` without explicit confirmation.
- Do not delete branches that are not fully merged; use `-d`, not `-D`,
  unless the user explicitly confirms.
- Keep the prompt short: state that the MR is closed and ask whether to remove
  the local worktree now.
