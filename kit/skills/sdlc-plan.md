---
name: sdlc-plan
description: Step 3 of the SDLC workflow. Produce the technical plan and, for user-facing work, the UI spec plus a standalone HTML preview, and submit them as a plan PR that the owner approves by merging. Also corrects specs that a Builder or Checker found wrong. Bugs get a root cause first. Use for Issues labeled step:plan.
---

# sdlc-plan — Step 3: Plan & UI Design

Two tracks: **Architect** (always) and **UI/UX** (user-facing work only). Both land in one plan PR.

```mermaid
flowchart TD
    I["Issue #N<br/>step:plan + ready"] --> T{"What is it?"}
    T -- "bug without root cause" --> R["Builder: reproduce,<br/>prove root cause"]
    R --> A
    T -- "Spec Problem comment" --> F["Architect corrects the spec"]
    F -- "approved plan still holds" --> B["back to step:build + ready"]
    F -- "approved plan changes" --> PR
    T -- "new work" --> A["Architect: plan.md"]
    T -- "new work with a UI" --> UI["UI/UX: ui-spec.md + preview.html"]
    A --> PR["Plan PR<br/>step:plan + needs-owner"]
    UI --> PR
    PR --> O{{"Owner merges plan PR"}}
    O -- "changes requested" --> A
    O -- "merged" --> H["step:handoff + ready"]
```

## Input Baton

- Issue `#N` labeled `step:plan` + `ready`: Goal, Non-Goals, Done Criteria, Settled Decisions and approach (if grilled).
- Repo `AGENTS.md`, `docs/sdlc/glossary.md`, and the related rows of `docs/sdlc/decisions.md`, if they exist.

Start in a fresh session (see `AGENTS.md`). Claim first: `ready` → `in-progress`.

## Bugs: Root Cause First

If `#N` says `Type: bug` and has no **Root Cause** comment, the **Builder** goes first, following "Bugs" in `sdlc-build` up to the Root Cause comment, without changing product code. Then:

- The fix is `size:small`: fix the size label and move to `step:build` + `ready`. No plan needed.
- Otherwise: back to `step:plan` + `ready` for the Architect.
- It cannot be reproduced: say what was tried and set `step:plan` + `needs-owner`. Never design a fix for an unreproduced bug.

## Wrong Specs

If the latest step comment on the Issue starts with **Spec Problem**, a Builder or Checker found the spec wrong or incomplete. The Architect decides:

- **The approved plan still holds** (a missing detail, a wrong file name or signature): correct the spec in the Issue body, comment what changed, and move back to `step:build` + `ready`.
- **The approved scope, contracts, or decisions change:** update `plan.md` in a new plan PR, explain what changed, and set `step:plan` + `needs-owner`. After the merge, correct every affected child Issue, then move this one back to `step:build` + `ready`.
- **It was `size:small`:** fix the size label and plan it as new work.

## Architect Track → `docs/sdlc/issue-N/plan.md`

1. Read the Issue and the relevant code paths.
2. Write `plan.md` on branch `sdlc/issue-<N>-plan`:
   - **Summary**: approach in 2–4 lines.
   - **Approaches considered**: the 2–3 options and why this one. If grilled, copy the owner's choice.
   - **Architecture**: vertical Mermaid diagram (`flowchart TD`) of components and data flow.
   - **Data / API contracts**: table of endpoints, functions, events, schemas, and error shapes, with exact names and types.
   - **Fault-isolation boundaries**: every external auth, API, or collector dependency; how failure is detected, contained, and surfaced; which live non-mock fault tests prove it, and the safe environment they run in.
   - **Where tests go**: the public entry points the tests will use (an API route, a function, a screen), as few and as high-level as possible, and what each one catches. Merging the plan approves them, so the Builder does not ask again.
   - **Security** (`size:high-risk`): what could be abused or leaked, how the design prevents it, and how to undo a data change.
   - **Stack** (only while `AGENTS.md` still has `[..._CMD]` placeholders): proposed language, framework, and the install, typecheck, lint, test, and build commands. The first slice sets these up, including a working test runner, and fills in `AGENTS.md`.
   - **Decisions**: table mapping Settled Decisions to design choices; list any new open question for the owner. Add a **Related decisions** line with the IDs from `docs/sdlc/decisions.md` that this work must respect, or none, so later agents open only those.
   - **Proposed slices**: small, vertical, single-PR slices, each independently verifiable, with dependencies. If a change to make room for the feature is needed, it comes first.
   - **Big renames or replacements** that touch code in many places do not fit one slice. Do them in stages, with all checks passing after each: (1) add the new version beside the old one, (2) move the uses over in batches, one slice each, (3) delete the old version in a last slice that depends on every batch.

   | Slice | Delivers | Depends on | Done check |
   |---|---|---|---|
   | S1 | ... | — | ... |
   | S2 | ... | S1 | ... |
3. In the same PR, update the shared files described in `AGENTS.md`: add the Issue's Terms to `docs/sdlc/glossary.md`, and its Big Decisions plus any the plan itself makes to `docs/sdlc/decisions.md`. Reuse an existing Area name when one fits, so later agents find the row. Create a file only when it has a first row. List the new rows in the PR body.

If the plan raises a question that only something runnable can answer, follow "Prototype" in `sdlc-grill`.

## UI/UX Track

Only for user-facing work: the UI/UX Designer follows `sdlc-design` and delivers `ui-spec.md`, `preview.html`, and `preview.jpg` in `docs/sdlc/issue-N/`. If the project has no `docs/sdlc/design.md` and the owner has not picked a direction yet, move `#N` to `step:grill` + `ready` for that first.

## Plan PR

1. When all required tracks are done, commit everything in `docs/sdlc/issue-N/`, a new or changed `docs/sdlc/design.md`, and any glossary or decision rows, push, and open one PR titled `Plan: <Issue title>` with `Refs #<N>`. Summarize the plan in the body and, for UI work, show `preview.jpg` and say how to open the preview.
2. Set `#N` to `step:plan` + `needs-owner` and link the PR. **Merging this PR is the owner's approval of the plan.** No slicing or coding before that.
3. Merged → `step:handoff` + `ready`. Changes requested → `step:plan` + `ready`, with the feedback on `#N`; update the same PR.

## Output Baton

- Plan PR with `plan.md`, and `ui-spec.md` + `preview.html` + `preview.jpg` for user-facing work, and new glossary or decision rows if any
- Or: a Root Cause comment (bugs), or a corrected spec (Spec Problem)

## Label Transition

| From | To |
|---|---|
| `step:plan` + `ready` | `step:plan` + `in-progress` |
| `step:plan` + `in-progress`, plan PR open | `step:plan` + `needs-owner` |
| `step:plan` + `needs-owner`, plan PR merged | `step:handoff` + `ready` |
| `step:plan` + `in-progress`, small bug or corrected spec | `step:build` + `ready` |
| `step:plan` + `in-progress`, no UI direction chosen yet | `step:grill` + `ready` |

## Telemetry

```bash
scripts/emit-sdlc-event.sh <repo> "#N" step:plan needs-owner <actor> "plan PR #P ready for approval"
```

## Visual-First

Architecture and flows as vertical Mermaid diagrams; decisions, contracts, and slices as tables; UI shown through `preview.html`.

## Handoff Ping

```text
Issue / PR: #N / plan PR #P
Artifact: <plan PR URL>
Label moved: step:plan + in-progress → step:plan + needs-owner
Next: Needs owner approval (merge the plan PR)
```
