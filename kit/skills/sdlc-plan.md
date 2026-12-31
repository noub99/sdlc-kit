---
name: sdlc-plan
description: Step 3 of the SDLC workflow. Produce the technical plan and, for user-facing work, the UI spec plus a standalone HTML preview, and submit them as a plan PR that the owner approves by merging. For high-risk work, a second vendor challenges the plan first. Also corrects specs that a Builder or Checker found wrong. Bugs get a root cause first. Use for Issues labeled step:plan.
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
    A --> PR["Plan PR"]
    UI --> PR
    PR -- "size:high-risk" --> CH["Another vendor<br/>challenges the plan"]
    CH -- "points raised" --> AN["Architect answers;<br/>what stays open is<br/>for the owner"]
    PR -- "other sizes" --> O
    CH -- "nothing to change" --> O
    AN --> O{{"step:plan + needs-owner<br/>Owner merges the plan PR"}}
    O -- "changes requested" --> A
    O -- "merged" --> H["step:handoff + ready"]
```

## Input Baton

- Issue `#N` labeled `step:plan` + `ready`: Goal, Non-Goals, Done Criteria, Settled Decisions and approach (if grilled).
- Repo `AGENTS.md`, `docs/sdlc/glossary.md`, and the related rows of `docs/sdlc/decisions.md`, if they exist.

Start in a fresh session (see `AGENTS.md`). Claim first: `scripts/sdlc claim <N> --as <vendor>/<model>`. It says whether you write the plan, challenge it, or answer a challenge.

## Bugs: Root Cause First

If `#N` says `Type: bug` and has no **Root Cause** comment, the **Builder** goes first, following "Bugs" in `sdlc-build` up to the Root Cause comment, without changing product code. Then:

- The fix is `size:small`: fix the size label and move it to `build ready`. No plan needed.
- Otherwise: move it to `plan ready` for the Architect.
- It cannot be reproduced: say what was tried and move it to `plan needs-owner`. Never design a fix for an unreproduced bug.

## Wrong Specs

If the latest step comment on the Issue starts with **Spec Problem**, a Builder or Checker found the spec wrong or incomplete. The Architect decides:

- **The approved plan still holds** (a missing detail, a wrong file name or signature): correct the spec in the Issue body, comment what changed, and move it to `build ready`. Add `--tests-again` if tests were already written and the change makes them wrong.
- **The approved scope, contracts, or decisions change:** update `plan.md` in a new plan PR, explain what changed, and submit it like a new plan. After the merge, correct every affected child Issue, then move this one back to `build ready`.
- **It was `size:small`:** fix the size label and plan it as new work.

## Architect Track → `docs/sdlc/issue-N/plan.md`

1. Read the Issue and the relevant code paths.
2. Write `plan.md` on branch `sdlc/issue-<N>-plan`:
   - **Summary**: approach in 2–4 lines.
   - **Approaches considered**: the 2–3 options and why this one. If grilled, copy the owner's choice.
   - **Architecture**: vertical Mermaid diagram (`flowchart TD`) of components and data flow. If the plan adds or reshapes a module that other code will use, see "Module Design" below.
   - **Data / API contracts**: table of endpoints, functions, events, schemas, and error shapes, with exact names and types.
   - **Outside facts**: everything the plan relies on that this repo cannot prove, such as how an API behaves, what a library version supports, or a price or limit. Look it up at the source that owns it (official docs, source code, the spec), for the version you will use, never from memory or a blog post. Table: fact, link, date checked. What you could not confirm is an open question, not a fact. Leave the section out if there are none.
   - **Owner setup**: what only the owner can do, such as opening an account, creating an API key, or paying for a service. Table: what, where to get it, the name of the variable, where it goes (`.env`, a GitHub secret, or both; offline only `.env`), and the first slice that needs it. Ask for test keys, not live ones. Leave it out if there is nothing.
   - **Fault-isolation boundaries**: every external auth, API, or collector dependency; how failure is detected, contained, and surfaced; which live non-mock fault tests prove it, and the safe environment they run in.
   - **Where tests go**: the public entry points the tests will use (an API route, a function, a screen), as few and as high-level as possible, and what each one catches. Merging the plan approves them, so the Builder does not ask again.
   - **Security** (`size:high-risk`): what could be abused or leaked, how the design prevents it, and how to undo a data change.
   - **Stack** (only while `AGENTS.md` still has `[..._CMD]` placeholders): proposed language and version, framework, and the install, typecheck, lint, test, and build commands. The first slice sets these up, including a working test runner, fills in `AGENTS.md`, and sets up the same tools in `.github/workflows/sdlc-checks.yml`.
   - **Decisions**: table mapping Settled Decisions to design choices; list any new open question for the owner. Add a **Related decisions** line with the IDs from `docs/sdlc/decisions.md` that this work must respect, or none, so later agents open only those.
   - **Proposed slices**: small, vertical, single-PR slices, each independently verifiable, with dependencies and a size. In a high-risk feature, a slice that touches none of the risky parts can be `size:normal`; if unsure, it is `size:high-risk`. Two slices that change the same file, such as the one that starts the app, depend on each other. If a change to make room for the feature is needed, it comes first.
   - **Big renames or replacements** that touch code in many places do not fit one slice. Do them in stages, with all checks passing after each: (1) add the new version beside the old one, (2) move the uses over in batches, one slice each, (3) delete the old version in a last slice that depends on every batch.

   | Slice | Delivers | Size | Depends on | Done check |
   |---|---|---|---|---|
   | S1 | ... | normal | — | ... |
   | S2 | ... | high-risk | S1 | ... |
3. In the same PR, update the shared files described in `AGENTS.md`: add the Issue's Terms to `docs/sdlc/glossary.md`, and its Big Decisions plus any the plan itself makes to `docs/sdlc/decisions.md`. Reuse an existing Area name when one fits, so later agents find the row. Create a file only when it has a first row. List the new rows in the PR body.

If the plan raises a question that only something runnable can answer, follow "Prototype" in `sdlc-grill`.

### Module Design

Open the `codebase-design` skill: it helps you put much behavior behind a small interface that is easy to test. If your tool does not list it, read `~/.agents/skills/codebase-design/SKILL.md`. If it is not installed, follow `AGENTS.md`. Where it differs, this workflow wins:

| Topic | Follow |
|---|---|
| Its words (module, seam, depth) | Use them in `plan.md`, but keep the headings above, and explain them in plain words to the owner |
| `GLOSSARY.md` and ADRs | `docs/sdlc/glossary.md` and `docs/sdlc/decisions.md` |
| Designing the interface several ways with subagents | Only if it will be hard to change later. The best 2-3 go under "Approaches considered"; do not ask the owner separately |
| Deleting old tests | Only tests the plan names, each with the new test that replaces it |

## UI/UX Track

Only for user-facing work: the UI/UX Designer follows `sdlc-design` and delivers `ui-spec.md`, `preview.html`, and `preview.jpg` in `docs/sdlc/issue-N/`. If the project has no `docs/sdlc/design.md` and the owner has not picked a direction yet, move `#N` to `grill ready` for that first.

## Plan PR

1. When all required tracks are done, commit everything in `docs/sdlc/issue-N/`, a new or changed `docs/sdlc/design.md`, and any glossary or decision rows, push, and open one PR titled `Plan: <Issue title>` with `Refs #<N>`. Summarize the plan in the body and, for UI work, show `preview.jpg` and say how to open the preview.
2. `scripts/sdlc submit <N> <P> --as <vendor>/<model>`. A `size:high-risk` plan goes to a second vendor first, see "Challenge". Everything else goes to the owner. **Merging this PR is the owner's approval of the plan.** No slicing or coding before that.
3. The owner approves in chat → `scripts/sdlc approve <P> "<their words>"`, then `scripts/sdlc merge <P>`. The owner merged it on GitHub → only the second command. Both lead to `step:handoff` + `ready`.
4. Changes requested → `scripts/sdlc move <N> plan ready "<feedback>"`; update the same PR.

A plan PR changes only `docs/sdlc/`. Anything else goes through Build and Check.

## Challenge

For `size:high-risk` plans, when the project has two or more vendors. You are the second one, in a fresh session. Do not rewrite the plan; find what is wrong with it while that is still cheap.

1. Read the Issue first, and note how **you** would build it and what could go wrong. Only then read the plan, so that it does not lead you.
2. Look for: a Done Criterion or fault nobody covers, a way to abuse or leak something, a change that cannot be undone, a contract that two slices could read differently, and a much simpler way.
3. Write only the points that would change the result, not style:

   ```markdown
   | # | The plan says | Problem, with an example | Do this instead |
   |---|---|---|---|
   ```
4. Nothing to change → `scripts/sdlc pass <P> <SHA> <file>`. Otherwise → `scripts/sdlc send-back <P> <SHA> <file>`.

**The Architect answers** every point in the same PR: change the plan, or say why not. Where the two of you still disagree, do not settle it. Put it at the top of the PR body under **For you to decide**, with both sides in one line each and your recommendation, and submit again. There is one round; the owner decides the rest.

## Output Baton

- Plan PR with `plan.md`, and `ui-spec.md` + `preview.html` + `preview.jpg` for user-facing work, and new glossary or decision rows if any
- Or: a Root Cause comment (bugs), or a corrected spec (Spec Problem)

## Visual-First

Architecture and flows as vertical Mermaid diagrams; decisions, contracts, and slices as tables; UI shown through `preview.html`.
