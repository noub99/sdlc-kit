---
name: sdlc-grill
description: Step 2 of the SDLC workflow. Read the project first, then question the owner in short rounds, each question with a recommended answer, until scope, edge cases, and open decisions are settled, and agree on an approach from 2-3 options. Records Settled Decisions on the Issue. Use for Issues labeled step:grill.
---

# sdlc-grill — Step 2: Grill

## Input Baton

- Issue `#N` labeled `step:grill` + `ready`, with Goal, Non-Goals, Done Criteria.
- `docs/sdlc/glossary.md`, and the related rows of `docs/sdlc/decisions.md`, if they exist (see `AGENTS.md`).

## Steps

1. Claim the Issue: `ready` → `in-progress`.
2. **Look before asking.** Read the code, docs, Issues, and links the request touches, until you can explain how that part works today. Start by telling the owner in a few lines what you found and how you understand the request, so they can correct you.
3. List open decisions: scope edges, users, data sources, error cases, UI expectations, constraints, what "done" looks like. Strike out each one the project already answers. For one with an obvious default, state the default instead of asking.
4. **Ask in rounds.** One round holds every question that can be answered now, and only those whose answer changes what gets built. A question that depends on another open answer waits for a later round. Number the questions, and word each so that "yes" accepts your recommendation:

   ```markdown
   **Q1. <topic>:** <question, with the options>
   Recommended: <answer, and why in a few words>
   ```

   Wait for the answers, then work out the next round. "Yes to all" accepts every recommendation. Stop when nothing is open.
5. **Settle the words.** If the owner uses a term loosely, or against the glossary, ask which meaning they want and record it under Terms.
6. **Prototype what words cannot settle.** If the owner would have to see or try something to decide, such as a set of rules, a calculation, a flow, or a layout, see "Prototype" below. For user-facing work in a project without `docs/sdlc/design.md`, the UI/UX Designer shows three directions to choose from: follow "Direction" in `sdlc-design`.
7. **Propose approaches.** Once the need is clear, show 2–3 real ways to build it, what each trades off, and which you recommend. The owner picks. If only one way makes sense, say so and why.
8. Append to Issue `#N`:

   ~~~markdown
   ## Settled Decisions
   | # | Question | Decision |
   |---|---|---|
   | D1 | ... | ... |

   ## Approach
   **Chosen:** <approach, and why>
   **Not chosen:** <alternative: reason>

   ## Terms
   | Term | Meaning | Do not call it |
   |---|---|---|

   ## Big Decisions
   <IDs from the table above that belong in `docs/sdlc/decisions.md` (see `AGENTS.md`), or none>

   ## Scope
   ```mermaid
   flowchart TD
       A["In scope: ..."] --> B["..."]
       X["Out of scope: ..."]
   ```

   ## Deferred
   - <item, and who decides later>
   ~~~

   Record defaults you chose yourself as "(agent's default)", never as the owner's decision.
9. Update Done Criteria and the size label if the answers changed them.
10. **Owner goes quiet:** save the decisions so far on the Issue, list the open questions in a comment, and set `needs-owner`.
11. **Preferences:** if the owner states how they like to work (e.g. "visualize this", "keep replies short"), follow it now and leave a **Lesson** comment of type `preference` (see `AGENTS.md`).

## Prototype

A prototype is throwaway code that answers **one question**. The Builder makes it for logic, the UI/UX Designer for looks.

- Write the question at the top, and mark it as a prototype.
- Easy to try: one HTML file that opens in a browser, or one command. Show what changes after every action.
- No tests, polish, or real data. Never connect it to production.
- Push it to `sdlc/issue-<N>-prototype`. No PR, and never merge it.
- Comment on `#N`: the question, the link, how to try it, and your recommended answer. If the owner is not there to answer, set `step:grill` + `needs-owner`.
- Record the answer as a Settled Decision with a link to the prototype. The real code is written fresh in Build, test first.

## Output Baton

- Issue `#N` with Settled Decisions, terms, chosen approach, scope diagram, and updated Done Criteria.

## Label Transition

| From | To |
|---|---|
| `step:grill` + `ready` | `step:grill` + `in-progress` |
| `step:grill` + `in-progress` | `step:plan` + `ready` |
| `step:grill` + `in-progress`, owner quiet or trying a prototype | `step:grill` + `needs-owner` |
| `step:grill` + `needs-owner`, owner answered | `step:grill` + `ready` |

## Telemetry

```bash
scripts/emit-sdlc-event.sh <repo> "#N" step:grill done <actor> "<n> decisions settled"
```

## Visual-First

Show the scope and main flow as a vertical Mermaid diagram in the Issue, compare approaches in a table, and summarize decisions as a table.

## Handoff Ping

```text
Issue / PR: #<N>
Artifact: <Issue URL>
Label moved: step:grill + in-progress → step:plan + ready
Next: step:plan
```
