---
name: sdlc-capture
description: Step 1 of the SDLC workflow. Turn a rough request into a crisp GitHub Issue with Goal, Non-Goals, and verifiable Done Criteria, size it (small, normal, high-risk), then route it to grill, plan, or build. Use when the owner brings new work.
---

# sdlc-capture — Step 1: Capture

```mermaid
flowchart TD
    R["Owner request"] --> I["Issue #N<br/>Goal, Non-Goals, Done Criteria"]
    I --> S{"Size?"}
    S -- "small" --> B["step:build + ready"]
    S -- "normal or high-risk" --> Q{"Open decisions?"}
    Q -- "yes" --> G["step:grill + ready"]
    Q -- "no" --> P["step:plan + ready"]
```

## Input Baton

- The owner's request in any form (message, notes, bug report).
- Repo `AGENTS.md`.

## Steps

1. Search open Issues for duplicates; link instead of duplicating.
2. Read enough of the project to know what the request touches. You need this to size it.
3. Create Issue `#N` with this body:

   ```markdown
   ## Goal
   <one or two sentences: the outcome, not the implementation>

   ## Non-Goals
   - <explicitly excluded>

   ## Done Criteria
   - [ ] <verifiable, observable condition>
   - [ ] <...>

   ## Context
   <links, screenshots, repro steps for bugs; mark bug reports with "Type: bug">
   ```

4. Add one size label, using the size table in `AGENTS.md`. High-risk always wins: a one-line change to login is `size:high-risk`. If you are unsure between two sizes, pick the larger.
5. Route it:

   | Request | Route |
   |---|---|
   | `size:small`, including a small bug | `step:build` + `ready` |
   | `size:normal` or `size:high-risk`, nothing left to decide | `step:plan` + `ready` |
   | `size:normal` or `size:high-risk`, with open decisions | `step:grill` + `ready` |
   | Any other bug | `step:plan` + `ready` (the Builder finds the root cause first) |

   User-facing work without a `docs/sdlc/design.md` in the project always has an open decision: how it should look. Unless it is `size:small`, send it to `step:grill`.

6. For `size:small`, the Issue is the spec, so the Builder must be able to work from it alone. Add to Context: the files or area to change, and what must not change.

Use `step:capture` + `in-progress` only while the Issue is still being written.

## Output Baton

- GitHub Issue `#N` with Goal, Non-Goals, Done Criteria, one size label, one step label, and `ready`.

## Label Transition

| From | To |
|---|---|
| (new) / `step:capture` | `step:grill`, `step:plan`, or `step:build`, + `ready` |

## Telemetry

```bash
scripts/emit-sdlc-event.sh <repo> "#N" step:capture done <actor> "<size>, <route>"
```

## Visual-First

If the request involves a flow or several parts, add a small vertical Mermaid diagram to the Issue body.

## Handoff Ping

```text
Issue / PR: #<N>
Artifact: <Issue URL>
Label moved: (new) → step:<grill|plan|build> + ready, size:<size>
Next: step:<grill|plan|build>
```
