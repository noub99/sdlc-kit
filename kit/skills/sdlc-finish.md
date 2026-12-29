---
name: sdlc-finish
description: Step 8 of the SDLC workflow. After the last slice of a feature is merged, test the whole feature end to end against the owner's original goal and Done Criteria, then close the parent Issue or open new Issues for the gaps. Use for Issues labeled step:finish.
---

# sdlc-finish — Step 8: Finish the Feature

Every slice can pass on its own while the feature still misses its goal. This step checks the whole.

```mermaid
flowchart TD
    N["Parent #N<br/>all children closed<br/>step:finish + ready"] --> T["Test the whole feature<br/>on the latest default branch"]
    T --> D{"Goal and all<br/>Done Criteria met?"}
    D -- "yes" --> C["Finish report<br/>close #N"]
    D -- "no" --> G["New child Issue per gap<br/>#N → step:finish + blocked"]
    G --> B["step:build + ready"]
```

Only for features that were split into slices. A single-PR Issue is complete after Merge & Garden.

## Input Baton

- Parent `#N` labeled `step:finish` + `ready`, with every `Depends on #<M>` child closed.
- The parent's original Goal, Non-Goals, Done Criteria, and Settled Decisions; `docs/sdlc/issue-N/`.

## Steps

1. Claim `#N`: `ready` → `in-progress`. Use a fresh session that did not build the feature.
2. Follow the **Safety** rules in `sdlc-check`: your own copy, never production. Check out the latest default branch.
3. Run every verification command in `AGENTS.md`.
4. Use the feature the way its user would, from start to end, across all slices. Check each Done Criterion of the **parent**, not of the slices. For UI, check each main flow at mobile and desktop widths.
5. Look for what slices miss: steps that do not connect, inconsistent wording or data between them, leftover placeholders or flags, and docs that no longer match.
6. Comment the finish report on `#N`:

   ```markdown
   ## Finish Report — <default branch> @ <SHA>
   **Result: COMPLETE | GAPS FOUND**
   **Not tested:** <what and why, or none>

   | Done Criterion | Result | Evidence |
   |---|---|---|

   **Gaps:** <child Issue links, or none>
   ```

7. **COMPLETE:** close `#N` and tell the owner in a few lines what they now have and how to try it. If this was the last open Issue, ask whether the project is done; if so, run Step 9 in `sdlc-garden`.
8. **GAPS FOUND:** open one child Issue per gap from `templates/spec-template.md`, with the parent's size, as `step:build` + `ready`. If a gap needs a design decision, use `step:plan` + `ready`. Add `Depends on #<M>` lines to `#N` and set it to `step:finish` + `blocked`.

An idea that goes beyond the original Goal is not a gap. Suggest it to the owner as a new request.

## Output Baton

- Finish report on `#N`, and `#N` closed or waiting for new child Issues.

## Label Transition

| From | To |
|---|---|
| `step:finish` + `blocked`, all children closed | `step:finish` + `ready` |
| `step:finish` + `ready` | `step:finish` + `in-progress` |
| `step:finish` + `in-progress`, complete | closed |
| `step:finish` + `in-progress`, gaps | `step:finish` + `blocked` |

## Telemetry

```bash
scripts/emit-sdlc-event.sh <repo> "#N" step:finish <complete|gaps> <actor> "<summary>"
```

## Visual-First

Result first, then the criteria table and screenshots of the main flow.

## Handoff Ping

```text
Issue / PR: #N
Artifact: <finish report URL>
Label moved: step:finish + in-progress → closed | step:finish + blocked
Next: done | step:build (#M)
```
