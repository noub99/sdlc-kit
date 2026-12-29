---
name: sdlc-handoff
description: Step 4 of the SDLC workflow. After the owner merges the plan PR, make the feature branch and slice the plan into small single-PR child Issues whose bodies contain the complete, self-contained spec. Use for Issues labeled step:handoff.
---

# sdlc-handoff — Step 4: Slice & Spec

```mermaid
flowchart TD
    P["Parent #N<br/>step:handoff + ready"] --> A{"Plan PR merged?"}
    A -- "no" --> W["Back to step:plan + needs-owner"]
    A -- "yes" --> FB["Feature branch<br/>sdlc/feature-N"]
    FB --> S["Slice into single-PR children"]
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

1. **Claim:** `scripts/sdlc claim <N> --as <vendor>/<model>`.
2. Confirm the plan PR is merged. If not, move `#N` back to `plan needs-owner` and stop.
3. Slice the approved plan into **small, single-PR vertical slices**. Keep the order of a staged rename: new version first, then the batches, then the slice that deletes the old version, which depends on every batch. If one PR is enough, skip slicing: add the spec to `#N` itself, keep its Goal and Done Criteria, move it to `build ready`, and stop here. It needs no feature branch.
4. **Make the feature branch.** The slices collect there, so the default branch stays as it was until the owner has tried the whole feature:
   ```bash
   git fetch origin && git push origin origin/<default branch>:refs/heads/sdlc/feature-<N>
   ```
5. Create one child Issue `#M` per slice, in dependency order so the numbers exist when you need them:
   ```bash
   scripts/sdlc new <size from the plan> build <ready|blocked> "[S<k>] <slice outcome>" <body file> --as <vendor>/<model>
   ```
   - Body: the filled-in `templates/spec-template.md`. **The Issue body is the spec**; there is no separate spec file.
   - `blocked` if it depends on another slice. The body then starts with one `Depends on #<M>` line per dependency.
   - Keep the line `Parent: #<N>`. It tells the Builder and the command which feature branch to use.
6. Each spec must stand alone. A Builder with no chat history needs: context and settled decisions, the related decision IDs from the plan, strict in/out of scope, exact names and types for every contract, the tests that prove each done criterion and where they go, the UI spec link, and the outside facts, owner setup, and safe fault scenarios it needs. Two slices that share a contract must name it identically. Leave no "TBD" or "handle edge cases": one vendor writes the tests from this and another the code, and they must understand the same thing.
7. Compare the slices with the plan and the parent's Done Criteria. Every criterion must be covered by at least one slice.
8. Update parent `#N`: add one `Depends on #<M>` line per child, a slice table, and the dependency graph. Then `scripts/sdlc move <N> finish blocked "<k> slices created"`; it becomes `ready` when all children are closed.

   ```mermaid
   flowchart TD
       M1["#M1 Slice 1<br/>ready"] --> M2["#M2 Slice 2<br/>blocked"]
       M1 --> M3["#M3 Slice 3<br/>blocked"]
       M2 --> M4["#M4 Slice 4<br/>blocked"]
       M3 --> M4
   ```

## Output Baton

- Branch `sdlc/feature-<N>`.
- Child Issues `#M`, each containing its complete spec.
- Parent `#N` with dependencies, slice table, and graph.

## Visual-First

Slice dependency graph as vertical Mermaid; slices as a table.
