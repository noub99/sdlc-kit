---
name: sdlc-handoff
description: Step 4 of the SDLC workflow. After the owner merges the plan PR, slice the plan into small single-PR child Issues whose bodies contain the complete, self-contained spec. Use for Issues labeled step:handoff.
---

# sdlc-handoff — Step 4: Slice & Spec

```mermaid
flowchart TD
    P["Parent #N<br/>step:handoff + ready"] --> A{"Plan PR merged?"}
    A -- "no" --> W["Back to step:plan + needs-owner"]
    A -- "yes" --> S["Slice into single-PR children"]
    S --> C1["#M1 step:build + ready<br/>spec in the Issue"]
    S --> C2["#M2 step:build + blocked<br/>Depends on #M1"]
    C1 --> G["Parent #N<br/>step:finish + blocked"]
    C2 --> G
```

## Input Baton

- Parent Issue `#N` labeled `step:handoff` + `ready`, with its plan PR merged.
- On the default branch: `docs/sdlc/issue-N/plan.md`, and `ui-spec.md` + `preview.html` if user-facing.
- `templates/spec-template.md`.

## Steps

1. Claim `#N`: `ready` → `in-progress`.
2. Confirm the plan PR is merged. If not, move `#N` back to `step:plan` + `needs-owner` and stop.
3. Slice the approved plan into **small, single-PR vertical slices**. Keep the order of a staged rename: new version first, then the batches, then the slice that deletes the old version, which depends on every batch. If one PR is enough, skip slicing: add the spec to `#N` itself, keep its Goal and Done Criteria, move it to `step:build` + `ready`, and stop here.
4. Create one child Issue `#M` per slice, in dependency order so the numbers exist when you need them:
   - Title: `[S<k>] <slice outcome>`.
   - Body: the filled-in `templates/spec-template.md`. **The Issue body is the spec**; there is no separate spec file.
   - Size label: same as the parent.
   - No dependencies: `step:build` + `ready`. Otherwise `step:build` + `blocked`, and the body starts with one `Depends on #<M>` line per dependency.
5. Each spec must stand alone. A Builder with no chat history needs: context and settled decisions, the related decision IDs from the plan, strict in/out of scope, exact names and types for every contract, the tests that prove each done criterion and where they go, the UI spec link, and safe fault scenarios where relevant. Two slices that share a contract must name it identically. Leave no "TBD" or "handle edge cases".
6. Compare the slices with the plan and the parent's Done Criteria. Every criterion must be covered by at least one slice.
7. Update parent `#N`: add one `Depends on #<M>` line per child, a slice table, and the dependency graph. Set it to `step:finish` + `blocked`; it becomes `ready` when all children are closed.

   ```mermaid
   flowchart TD
       M1["#M1 Slice 1<br/>ready"] --> M2["#M2 Slice 2<br/>blocked"]
       M1 --> M3["#M3 Slice 3<br/>blocked"]
       M2 --> M4["#M4 Slice 4<br/>blocked"]
       M3 --> M4
   ```

## Output Baton

- Child Issues `#M`, each containing its complete spec.
- Parent `#N` with dependencies, slice table, and graph.

## Label Transition

| Issue | From | To |
|---|---|---|
| Parent `#N` | `step:handoff` + `ready` | `step:handoff` + `in-progress` |
| Parent `#N` | `step:handoff` + `in-progress` | `step:finish` + `blocked` |
| Child `#M` | (new) | `step:build` + `ready`, or `step:build` + `blocked` |
| Single-slice `#N` | `step:handoff` + `in-progress` | `step:build` + `ready` |

## Telemetry

```bash
scripts/emit-sdlc-event.sh <repo> "#N" step:handoff done <actor> "<k> slices created"
```

## Visual-First

Slice dependency graph as vertical Mermaid; slices as a table.

## Handoff Ping

```text
Issue / PR: #N (children #M1, #M2, ...)
Artifact: <child Issue URLs>
Label moved: #N step:handoff + in-progress → step:finish + blocked
Next: step:build (#M1)
```
