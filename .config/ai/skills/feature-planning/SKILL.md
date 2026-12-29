---
name: feature-planning
description: >-
  Use for planning and delivering a new feature end-to-end: requirements,
  architecture, phased implementation, documentation audit, commit/PR-or-MR
  iteration, and platform-neutral issue lifecycle planning through forge
  adapters. Not for small fixes, docs-only edits, or direct coding requests.
---

# Feature Planning

Use this skill when planning and delivering a new feature or another multi-phase
change end-to-end.

## When to use

- A new feature, integration, or change that touches several modules and needs
  requirements or architecture decisions.
- Work that benefits from phased handoffs between roles/models and a commit/MR
  iteration loop until the user is satisfied.

## When not to use

- Small bug fixes, docs-only edits, config tweaks, or direct “just implement X”
  requests.
- If project instructions define a different workflow, those instructions win.

## Language

Default to English for project artifacts. If the repository consistently uses
another language, use that language consistently for docs, issues, MRs, and
commits.

## Forge selection and issue lifecycle contract

- Detect the forge from the repo remote, `AGENTS.md`, or an explicit user URL.
  Use the matching adapter skill: GitLab -> `gitlab-interactions` plus
  `gitlab-merge-requests`; Gitea -> `gitea-interactions`; Codeberg/Forgejo ->
  a Gitea-compatible adapter or a dedicated Codeberg skill when conventions
  differ. Never assume GitLab.
- This skill emits only platform-neutral intents, for example `create_issue`,
  `update_issue`, `label_issue`, `deprecate_issue`, `close_issue`,
  `reopen_issue`, and `link_pr_to_issue`, each with target, fields, and reason.
  The adapter executes them after explicit confirmation.
- “Deprecate issue” has no universal state: represent it with a `deprecated`
  label plus explanatory comment, or close it with a reason, following project
  convention.
- Record issue/PR/MR identifiers in the Phase 1 handoff and in the PR/MR
  description. Keep detailed CLI/API mechanics in the adapter skill.

## Roles

- **Architect**: the most capable model. Owns requirements, debugging, and
  architectural decisions. May write throwaway repros or spikes, but never owns
  the final implementation.
- **Implementer**: a lighter but coding-strong model. Owns code writing only.
- **Auditor**: same model as Implementer or lighter, whichever fits the scope.
  Owns documentation coherence, cleanup, and git operations. These are simple,
  well-scoped tasks: they do not need the Implementer's intelligence.

## Phase 0 - Context intake (Architect)

1. Read the active project docs: `AGENTS.md`, `README.md`, `DEVELOPMENT.md`,
   `docs/adr/README.md`, and relevant level-1 docs.
2. Inspect the relevant code, tests, routes, and package layout.
3. Ask clarifying questions only when the answer materially changes the result.

## Phase 1 - Requirements and handoff (Architect)

1. Gather requirements, constraints, and explicit scope boundaries.
2. Propose architecture options, collect user feedback, and let the user decide.
3. Produce a handoff document. Minimum template:

```markdown
# <feature-name>

## Goal

## Requirements

## Non-goals / scope boundaries

## Chosen architecture

## Rejected alternatives and why

## File/module map

## Test expectations

## Open questions

## Forge / issue tracker

## Issue plan (intents)

## Related issues / PRs / MRs
```

## Phase 2 - Implementation (Implementer)

Use a separate session/model when available; otherwise treat the Phase 1 handoff
as a hard context boundary.

1. Start from the Phase 1 handoff document, not from scratch.
2. Follow the project's TDD rules: failing tests first when the project warrants
   it.
3. Keep changes scoped to the handoff; flag deviations back instead of
   improvising.

## Phase 3 - Documentation audit (Auditor)

- Verify docs are still coherent with the changes: update stale sections, add
  missing pieces, archive or delete dated files.
- Report a checklist of what changed and why.

## Phase 4 - Git operations (Auditor)

1. Inspect commit history for style; default to Conventional Commits without
   scope unless the repository says otherwise.
2. Propose 1-3 commit messages and let the user pick before committing.
3. Commit only after explicit confirmation. Push and create the MR only after
   the required confirmations, then iterate through user test cycles and feedback
   until the user is satisfied.
4. Merge only on explicit user satisfaction, after double confirmation and
   platform permission.

## Safety rules (always active)

- Never commit without user confirmation; never push or merge without double
  confirmation.
- No platform actions (issues, PR/MR comments, reviews) without permission;
  issue create/update/close/reopen are platform actions and must go through the
  selected forge adapter after confirmation.
- Propose options; never decide architecture unilaterally.
- Respect repository-specific ownership and approval controls, for example
  `dotfiles-manager` for dotfile git operations.
