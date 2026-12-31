---
name: sdlc-finish
description: Step 8 of the SDLC workflow. After the last slice joined the feature branch, test the whole feature end to end against the owner's original goal and Done Criteria. Then the owner tries it and approves it for the default branch, or new Issues close the gaps. Use for Issues labeled step:finish.
---

# sdlc-finish — Step 8: Finish the Feature

Every slice can pass on its own while the feature still misses its goal. This step checks the whole, and it is where the owner sees and approves the feature, once, instead of slice by slice.

```mermaid
flowchart TD
    N["Parent #N<br/>all children closed<br/>step:finish + ready"] --> PR["Feature PR<br/>sdlc/feature-N → default branch"]
    PR --> T["Test the whole feature<br/>on that exact commit"]
    T --> D{"Goal and all<br/>Done Criteria met?"}
    D -- "yes" --> O{{"Owner tries it<br/>step:finish + needs-owner"}}
    O -- "approves" --> C["Merge into the default branch<br/>close #N"]
    O -- "wants changes" --> G
    D -- "no" --> G["New child Issue per gap<br/>#N → step:finish + blocked"]
    G --> B["step:build + ready"]
```

Only for features that were split into slices. A single-PR Issue is complete after Merge & Garden.

## Input Baton

- Parent `#N` labeled `step:finish` + `ready`, with every `Depends on #<M>` child closed.
- The parent's original Goal, Non-Goals, Done Criteria, and Settled Decisions; `docs/sdlc/issue-N/`.

## Steps

1. **Claim:** `scripts/sdlc claim <N> --as <vendor>/<model>`, in a fresh session that did not build the feature.
2. **Open the feature PR** from `sdlc/feature-<N>` into the default branch, with `Refs #<N>`, unless it exists. If the default branch moved on, bring it in first with `scripts/sdlc gh pr update-branch <P>`. If that conflicts, create a child Issue for a Builder to solve it (see step 7).
3. Follow the **Safety** rules in `sdlc-check`: your own copy, never production. Check out the exact head of the feature PR and run `scripts/sdlc verify`.
4. Use the feature the way its user would, from start to end, across all slices. Check each Done Criterion of the **parent**, not of the slices. For UI, check each main flow at mobile and desktop widths.
5. Look for what slices miss: steps that do not connect, inconsistent wording or data between them, leftover placeholders or flags, and docs that no longer match. Read "Not tested" and "Merge risk" in the review of every slice: most were merged without the owner, so test those points now, or list them.
6. Write the finish report to a file outside the repo:

   ```markdown
   ## Finish Report — PR #<P> @ <SHA>
   **Result: COMPLETE | GAPS FOUND**
   **Not tested:** <what and why, from the slices too, or none>
   **Merge risk:** <easy | hard> to undo: <how>. Could break: <what, for whom, or nothing beyond this feature>

   **Try it yourself:** <the commands or link, then 3-5 steps in plain words, and what you should see>

   | Done Criterion | Result | Evidence |
   |---|---|---|

   **Gaps:** <child Issue links, or none>
   ```

7. **GAPS FOUND:** create one child Issue per gap from `templates/spec-template.md`, with `Parent: #<N>`: `scripts/sdlc new <size> build ready "<title>" <file>`, or `plan ready` if it needs a design decision. Add a `Depends on #<M>` line for each to `#N`. Then `scripts/sdlc send-back <P> <SHA> <report>`.
8. **COMPLETE:** `scripts/sdlc pass <P> <SHA> <report>`. Show the owner how to try it, what was not tested, and the merge risk. They decide after trying it, not from the report alone:
   - They approve → `scripts/sdlc approve <P> "<their words>"`, `scripts/sdlc merge <P>`, then `scripts/sdlc close <N>`.
   - They want changes → `scripts/sdlc move <N> finish ready "<their words>"`, claim it, and treat each change as a gap (step 7).
9. **Is a health check due?** This prints how many features were finished since the last one:
   ```bash
   last=$(scripts/sdlc gh issue list --state all --limit 1000 --json title,createdAt --jq '[.[] | select(.title | startswith("Code health check")) | .createdAt] | max // ""')
   scripts/sdlc gh pr list --state merged --limit 1000 --json headRefName,mergedAt --jq "[.[] | select((.headRefName | startswith(\"sdlc/feature-\")) and .mergedAt > \"$last\")] | length"
   ```
   At 3 or more, suggest one to the owner in a sentence. If they agree, see "Start" in `sdlc-health`.
10. If this was the last open Issue, ask whether the project is done; if so, run Step 9 in `sdlc-garden`.

**No feature branch?** Then the work began before the project had them, and its slices are already in the default branch. Test that, comment the report on `#N`, and close it.

An idea that goes beyond the original Goal is not a gap. Suggest it to the owner as a new request.

## Output Baton

- Feature PR with the finish report, merged after the owner approved it; or new child Issues for the gaps.

## Visual-First

Result first, then the criteria table and screenshots of the main flow.
