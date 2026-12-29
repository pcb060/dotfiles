---
name: gitea-interactions
description: Use when interacting with a Gitea instance such as gitea.com/pcb060/overydisc to inspect or manage repos, issues, pull requests, labels, dependencies, and related resources via the mcp_gitea connector, with explicit confirmation before mutations.
---

# Gitea Interactions

## When to use

Use this skill whenever a task requires reading or changing resources on a
Gitea instance, especially `gitea.com` projects such as the private
`pcb060/overydisc` repository. It applies inside a local checkout and when the
user provides a Gitea URL or `owner/repo` without a local checkout.

Local Git operations and offline edits do not themselves require this workflow.

Codeberg runs Forgejo, a Gitea-compatible fork, so the same API shape usually
applies with a different host; use a dedicated Codeberg skill when its
conventions differ enough to matter.

## Resolve the target

1. Derive `host`, `owner`, and `repo` from the user's URL/request and the local
   remote when available. Example: `git@gitea.com:pcb060/overydisc.git` maps to
   host `gitea.com`, owner `pcb060`, repo `overydisc`. Never assume a host.
2. Verify with a read-only call before any mutation:
   `tools.mcp_gitea.repo_read({ method: "get", owner, repo })`.
3. Check `private`, `permissions`, `default_branch`, merge-style settings, and
   whether issues/pull requests are enabled. A successful read does not prove
   write permission; check the target resource before mutating.

Never print tokens, read credential stores into the conversation, embed secrets
in arguments or URLs, or send credentials to a different host. The connector
owns authentication; ask the user to fix auth locally when needed.

## Tool selection

Prefer the connected `mcp_gitea` tools for Gitea API operations:

- Read: `repo_read`, `list_issues`, `issue_read`, `list_pull_requests`,
  `pull_request_read`, `get_repository_tree`.
- Write: `issue_write`, `pull_request_write`, `repo_write`,
  `pull_request_review_write`.

Use narrow read-only queries first. Handle pagination with `page`/`per_page` and
state any deliberate limits; do not present one page as the full result.

## Overydisc conventions

When the target is `pcb060/overydisc`, follow the project approach:

- Operational tracking lives on the Gitea issue tracker; `PLANS.md` maps
  `PLAN-xxx` entries to Gitea issues, currently #1-#11.
- Issue titles commonly start with `PLAN-xxx:` and labels use
  `feature`/`improvement` plus `priority:high|medium|low`.
- Pull requests come from `vibe/<slug>` branches, use Conventional Commit style
  titles, default to squash merges, and delete the branch after merge.
- The repo is private; still keep tokens, env values, cookies, and personal
  data out of issues, PRs, comments, logs, and summaries.
- Project artifacts are in English unless the repo says otherwise.

These are defaults for that repo, not global Gitea rules; adapt to the target
project's docs.

## Execution and safety

- Before changing remote state, show host, `owner/repo`, intended action,
  method, and relevant fields, then obtain explicit confirmation under the
  general Git Safety rules. This includes issue create/update/close/reopen,
  comments, labels, dependencies, PR create/update/close/reopen/merge, reviews,
  and repo settings.
- Issue lifecycle mapping: create with `issue_write(method="create")`; update
  with `method="update"`; close/reopen by updating `state` to `closed`/`open`;
  deprecate with a `deprecated` label plus comment or close with reason when the
  project convention says so; link PRs via issue dependencies or explicit
  references in the PR body.
- After a timeout or ambiguous write failure, read back the remote state before
  retrying, to avoid duplicate issues, comments, or PRs.
- Verify after every mutation with the matching read call and report the
  resource `html_url`, number, and final state.
- Never use an API mutation as a fallback for a Git push, and never push without
  the required separate confirmations.

## Related skills

- `feature-planning` emits platform-neutral issue intents and delegates Gitea
  execution to this skill.
- For GitLab, use `gitlab-interactions` and `gitlab-merge-requests` instead.
