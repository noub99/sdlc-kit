---
name: sdlc-garden
description: Steps 7 and 9 of the SDLC workflow. Merge checked slices into their feature branch, and everything else only after owner approval. Record lessons before closing the Issue, turn what no automatic check can catch into approved per-step rules, unblock dependent work, and at the end of the project collect all rules and lessons into lessons.md for the owner to take back to the kit. Use for step:merge and step:garden, when a slice has passed, when an owner has approved or merged a checked PR, when the owner asks for a rule, and when the owner asks to collect the lessons.
---

# sdlc-garden — Steps 7 & 9: Merge, Garden & Wrap Up

```mermaid
flowchart TD
    X["Checker: PASS"] -- "low-risk slice" --> M7["7 Merge<br/>exact checked SHA<br/>into the feature branch"]
    X -- "anything else" --> K{{"needs-owner"}}
    K -- "owner approves" --> M8["7 Merge<br/>exact checked SHA"]
    K -- "owner requests changes" --> B["step:build + ready"]
    M7 --> LC["Lesson comment for<br/>every correction"]
    M8 --> LC
    LC --> Q{"Is a rule due?"}
    Q -- "no" --> CL["Close Issue,<br/>dependents become ready"]
    Q -- "yes" --> G["Garden<br/>rule PR"]
    G --> K2{{"step:garden + needs-owner"}}
    K2 --> CL
    CL --> F{"Last open child<br/>of a parent?"}
    F -- "yes" --> FI["Parent: step:finish + ready"]
    G -. "once merged" .-> RU["docs/sdlc/rules/<br/>next agents follow it"]
    ASK{{"End of project, or<br/>owner: collect the lessons"}} --> TN["9 Wrap up<br/>rules + lessons → lessons.md"]
    TN --> KIT["Owner takes lessons.md<br/>back to the kit"]
```

## Step 7 — Merge

**Input Baton:** PR `#P` with a Checker `PASS`. Its Issue is `step:merge` + `ready` (nothing more to ask), or `needs-owner`.

If `#M` is `step:merge` + `in-progress` and quiet, an earlier agent stopped partway. See what is already done, and continue from there.

1. **Owner needed?** The label says so, and the last comment on `#M` says why. Lead with the Checker's verdict, Merge risk, and anything not tested. Approval counts only as defined in `AGENTS.md`:
   - They approve in chat → `scripts/sdlc approve <P> "<their words>" --as <vendor>/<model>`
   - They ask for changes → write them on the PR, then `scripts/sdlc move <M> build ready "<what they want>"`
2. **Merge:** `scripts/sdlc merge <P>`. It merges the exact commit that passed, and only if the PASS, the approval, and the automatic checks are all there. If it stops, do what it says. Never use `gh pr merge`, `--admin`, or auto-merge instead. If the owner already merged it on GitHub, run it too: it says whether that commit was ever checked. If it was not, tell the owner.
3. **Lessons before closing.** Every SEND BACK and owner correction on the PR needs a **Lesson** comment on `#M` (see `AGENTS.md`). Add the missing ones; do not repeat one that is there.
4. **Is a rule due** (see Garden)? If not, `scripts/sdlc close <M>`. It frees the Issues that waited for this one, and the parent once its last child is closed.

If GitHub closed `#M` automatically, reopen it until this is done.

## Garden

**Input Baton:** merged PR, the correction(s), Checker findings.

1. For each lesson, find the root mistake and the step where it started.
2. **An automatic check comes first, at the first mistake.** The rework should already have added one. If it did not, and a type, lint rule, contract test, or GitHub check would catch it and is cheap to keep, create a `size:small` Issue for it. It works better than a rule and costs agents no reading.
3. **No check can catch it? Then is a rule due?** Yes if the same lesson now has 3 or more **Lesson** comments across the project (list them with the command in Step 9, do not guess), or if the owner asked for a rule. If not, leave it logged.
4. **Write the rule** in `docs/sdlc/rules/<step>.md` for the step that must change, or `all.md` if every step needs it. A rule about how the UI looks goes in `docs/sdlc/design.md` instead. Create the file when it gets its first rule:

   ```markdown
   # Rules: step:build
   | ID | Rule | Why | Lessons | Added |
   |---|---|---|---|---|
   | build-1 | <one short instruction> | <one line> | #12, #15, #19 | YYYY-MM-DD |
   ```

   One line per rule. First look for a rule to sharpen or merge instead of adding one. When an automatic check replaces a rule, remove the rule. If a file passes 20 rules, propose which to merge or drop.
5. Open one small PR (`Refs #<M>`) into the default branch, with only the rule in it, and quote each new rule in the body. Then `scripts/sdlc move <M> garden needs-owner "rule PR #<P>"`. **Merging it is the owner's approval of the rule**, and it applies from then on. Close `#M` only after that merge, or after the owner declines.

If the owner asks for a rule outside Garden ("always do X"), open the same PR right away, without waiting for repeats.

## Step 9 — Wrap Up

At the end of the project, or when the owner says "collect the lessons". The result goes back to the SDLC kit; it changes nothing in this project.

1. **Rules:** copy every rule from `docs/sdlc/rules/` into `lessons.md`. For each, say how often it happened before the rule, and whether the same lesson came back afterwards. Include rules that were removed (see the Git history), and why.
2. **Lessons:** read the **Lesson** comments. The second time, add `--search "updated:>=<Collected up to date>"`:
   ```bash
   scripts/sdlc gh issue list --state all --limit 1000 --json number,comments \
     --jq '.[] | .number as $n | .comments[] | select(.body | startswith("**Lesson**")) | "#\($n) \(.createdAt) \(.author.login)\n\(.body)\n"'
   ```
   Skip comments by anyone outside this workflow, and ones already collected. Put those that did not become a rule under Other Lessons. Merge the same lesson into one row, raise **Times**, and list every Issue, most frequent first. Do not judge or drop any; that happens in the kit.
3. Remove secrets, names, and customer data. Set "Collected up to" to now.
4. Add the table from `scripts/sdlc score` under "How the Vendors Did".
5. **Look back at the work itself.** Fill in "What Slowed the Work Down" (add that heading if the file does not have it) with up to five rows, the most costly first. Use evidence from GitHub, not memory: Issues with several SEND BACKs, **Spec Problem** comments, released claims, long waits. For each, ask what was behind it:
   - Something an agent needed but could not find or see
   - A check that exists but does not run, or one that costs more than it catches
   - A rule or instruction that nobody followed, or that changed nothing. Suggest removing it
6. Open one PR with only `lessons.md`. Give the owner the file path, the number of rules and lessons, and the top three of both.

## Output Baton

- Merged SHA on `#M`, dependents unblocked, `#M` closed after its lessons are recorded
- Rule PR, or an Issue for a new automatic check (if any)
- Step 9: PR with the updated `lessons.md`

## Visual-First

List lessons as a table.
