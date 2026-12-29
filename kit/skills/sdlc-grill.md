---
name: sdlc-grill
description: Step 2 of the SDLC workflow. Read the project first, then question the owner in short rounds, each question with a recommended answer, until scope, edge cases, and open decisions are settled, and agree on an approach from 2-3 options. Records Settled Decisions on the Issue. Use for Issues labeled step:grill.
---

# sdlc-grill — Step 2: Grill

If the Issue says `Type: health check`, follow `skills/sdlc-health/SKILL.md` instead. If it says `Type: big idea` or `Map: #N`, read "Big Ideas: the Map" below first.

## Input Baton

- Issue `#N` labeled `step:grill` + `ready`, with Goal, Non-Goals, Done Criteria.
- `docs/sdlc/glossary.md`, and the related rows of `docs/sdlc/decisions.md`, if they exist (see `AGENTS.md`).

## Steps

1. **Claim:** `scripts/sdlc claim <N> --as <vendor>/<model>`.
2. **Look before asking.** Read the code, docs, Issues, and links the request touches, until you can explain how that part works today. Start by telling the owner in a few lines what you found and how you understand the request, so they can correct you.
3. List open decisions: scope edges, users, data sources, error cases, UI expectations, constraints, what "done" looks like. Strike out each one the project already answers. For one with an obvious default, state the default instead of asking. For one that hangs on a fact outside the project, look it up as "Outside facts" in `sdlc-plan` says; do not ask the owner for facts.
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
10. **Owner goes quiet:** save the decisions so far on the Issue, list the open questions in a comment, and `scripts/sdlc move <N> grill needs-owner "<what you ask>"`.
11. **Preferences:** if the owner states how they like to work (e.g. "visualize this", "keep replies short"), follow it now and leave a **Lesson** comment of type `preference` (see `AGENTS.md`).

## Prototype

A prototype is throwaway code that answers **one question**. The Builder makes it for logic, the UI/UX Designer for looks.

- Write the question at the top, and mark it as a prototype.
- Easy to try: one HTML file that opens in a browser, or one command. Show what changes after every action.
- No tests, polish, or real data. Never connect it to production.
- Push it to `sdlc/issue-<N>-prototype`. No PR, and never merge it.
- Comment on `#N`: the question, the link, how to try it, and your recommended answer. If the owner is not there to answer, move it to `grill needs-owner`.
- Record the answer as a Settled Decision with a link to the prototype. The real code is written fresh in Build, test first.

## Big Ideas: the Map

For an idea that one plan cannot hold. The big decisions are settled first, one small Issue each, so no session has to carry them all. `#N` becomes the map.

1. **With the owner, name the destination:** what will be true when this is done, and what is left out. Then go wide, not deep: which decisions does it take? If they fit in this session, you need no map; go on with the normal steps.
2. **Create one Issue per question that you can already ask precisely:** `scripts/sdlc new normal grill <ready|blocked> "Decide: <question>" <file>`. The body starts with `Depends on #<M>` if it waits for another answer, then `Map: #<N>`, the question, what depends on it, and how to settle it: ask the owner, look it up, or build a prototype.
3. **Add to `#N`** one `Depends on #<M>` line per question, and:

   ```markdown
   ## Map
   **Destination:** <one or two sentences>

   ### Decided
   - <answer in one line> (#<M>)

   ### Not clear enough to ask yet
   - <what you can tell is coming>

   ### Left out
   - <item: why>
   ```

   Then `scripts/sdlc move <N> grill blocked "<k> decisions to make"`.
4. **One question, one session.** Claim it, settle it with the steps above, and end it with `scripts/sdlc close <M> "<answer, and why>"`. Only the owner answers questions meant for the owner.
5. **`#N` becomes `ready` when all of them are closed.** Whoever claims it adds the answers under Decided. If something has now become clear enough to ask, repeat steps 2-3 for it.
6. **Nothing left to decide:** create one Issue per feature, as in `sdlc-capture`, with its Settled Decisions and `Depends on #<M>` where one needs another. Show the owner the list, then `scripts/sdlc close <N> "Split into #<a>, #<b>"`. Each feature goes through the normal steps.

## Output Baton

- Issue `#N` with Settled Decisions, terms, chosen approach, scope diagram, and updated Done Criteria.
- `scripts/sdlc move <N> plan ready "<n> decisions settled"`
- Or, for a question on a map: its answer, and the Issue closed.

## Visual-First

Show the scope and main flow as a vertical Mermaid diagram in the Issue, compare approaches in a table, and summarize decisions as a table.
