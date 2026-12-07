---
name: intent
description: Capture a new idea, feature, bug-driven change, or initiative as an intent (a proto-spec covering what is wanted, why, and under which constraints) before any design or implementation. Use when the user wants to write, draft, capture, or record an intent or intent.md, brainstorm or shape a new idea into something actionable, or start new work that has no agreed problem statement yet. Also use to update an existing intent's status or content.
---

# Intent

An intent records what is wanted and why, in the user's terms. It feeds the
next stage (a spec or plan), which decides how. Keep implementation details,
file lists, and design choices out of it.

## Workflow

1. **Interview before writing.** Ask only about gaps in what the user has
   already said. Cover:
   - What they cannot do today, and who is affected.
   - What "better" looks like from the user's side.
   - What is out of scope that someone might assume is included.
   - Hard constraints.
   - How they would tell it worked.

   Batch questions; do not ask one at a time.
2. **Choose the home** (see below) and tell the user which one and why.
3. **Write the draft** from the template. Anything the user did not confirm
   goes under Open questions. Never invent success criteria, constraints, or
   evidence.
4. **Have the user correct it.** Revise until they are satisfied.
5. **Save it.**
   - Repository: commit on a branch and follow the repository's pull
     request flow. Push or open a pull request only with permission.
   - Linear: save it as a document on the relevant project or issue.
6. **On acceptance**, set `Status: accepted`, create or link the Linear
   issue, and put its ID in the `Linear:` field. Keep the status in the file
   and in Linear in sync.

## Choosing the home

| Intent | Home |
|---|---|
| Public, single repository | `<repo>/intent/<slug>.md` |
| Spans several repositories | Linear document on the project or parent issue |
| Private: commercial plans, pricing, customers, security weaknesses | Linear document |
| Idea with no repository yet | Linear project description or document |

Repositories mirrored to public GitHub are public. Never write private
content into one, even on a branch. When unsure, ask, or default to Linear.

Name files `intent/<slug>.md`, using a short kebab-case slug of the outcome.
Do not put dates or Linear IDs in the filename.

## Template

```markdown
# Intent: <outcome in a few words>

Status: draft
Linear: <issue or project ID, once one exists>
Repos: <affected repositories>

## Problem

What is wrong or missing today, who it affects, and any evidence
(bug reports, Discord threads, metrics, the user's own friction).

## Outcome

What is true for users when this is done. Describe behavior,
not implementation.

## Success criteria

- Observable checks that prove the outcome.

## Scope

In:

- ...

Out:

- Things a reasonable person might assume are included but aren't.

## Constraints

Hard limits: supported platforms, compatibility, licensing, security,
dependencies to avoid, deadlines.

## Open questions

- Unknowns that block a spec.
```

Remove the placeholder guidance text from each section when filling it in.
Omit `Linear:` until an issue or project exists.

## Status

- `draft`: being written; open questions may remain.
- `accepted`: the user agreed to pursue it. Open questions are resolved or
  turned into constraints.
- `done`: the outcome shipped and the success criteria hold.
- `rejected`: the user decided not to pursue it. Keep the file and add a
  sentence saying why.

## After a spec exists

Keep editing the intent when the goal changes; git history records the
revisions. Do not add a revisions section. If a change contradicts an
accepted spec, tell the user the spec needs updating too.
