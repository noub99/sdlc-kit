---
name: sdlc-garden
description: Steps 7 and 9 of the SDLC workflow. Merge only after owner approval, record lessons before closing the Issue, turn mistakes into automatic checks or approved per-step rules, unblock dependent work, and at the end of the project collect all rules and lessons into lessons.md for the owner to take back to the kit. Use for step:merge and step:garden, when an owner has approved or merged a checked PR, when the owner asks for a rule, and when the owner asks to collect the lessons.
---

# sdlc-garden — Steps 7 & 9: Merge, Garden & Wrap Up

```mermaid
flowchart TD
    K{{"step:check + needs-owner<br/>Checker PASS"}} -- "owner approves" --> M7["7 Merge<br/>exact checked SHA"]
    K -- "owner requests changes" --> B["step:build + ready"]
    M7 --> U["Unblock dependent Issues"]
    U --> LC["Lesson comment for<br/>every correction"]
    LC --> Q{"Check worth adding,<br/>or rule due?"}
    Q -- "no" --> CL["Close Issue"]
    Q -- "yes" --> G["Garden<br/>guardrail or rule PR"]
    G --> K2{{"step:garden + needs-owner"}}
    K2 --> CL
    CL --> F{"Last open child<br/>of a parent?"}
    F -- "yes" --> FI["Parent: step:finish + ready"]
    G -. "once merged" .-> RU["docs/sdlc/rules/<br/>next agents follow it"]
    ASK{{"End of project, or<br/>owner: collect the lessons"}} --> TN["9 Wrap up<br/>rules + lessons → lessons.md"]
    TN --> KIT["Owner takes lessons.md<br/>back to the kit"]
```

## Step 7 — Merge

**Input Baton:** PR `#P` with a Checker `PASS`, Issue `#M` labeled `step:check` + `needs-owner`.

If `#M` is `step:merge` or `step:garden` + `ready`, an earlier agent stopped partway. Claim it, see what is already done, and continue from there.

1. When you ask for approval, lead with the Checker's verdict, Merge risk, and anything not tested. Confirm owner approval for **this** PR, as defined in `AGENTS.md`. If the owner requests changes instead, record them on the PR and move `#M` to `step:build` + `ready`.
2. Move `#M` to `step:merge` + `in-progress`.
3. Merge the exact commit that passed. GitHub refuses if the head changed:
   ```bash
   gh pr merge <P> --squash --match-head-commit <SHA from the PASS review>
   ```
   If it is refused because the head changed, move `#M` to `step:check` + `ready`. Never use `--admin` or enable auto-merge.
   If the owner already merged it, compare the merged PR's head with the SHA that passed. If they differ, tell the owner which commits were never checked.
4. Record the merged SHA on `#M`.
5. **Unblock:** move Issues that depended on `#M` from `blocked` to `ready` if their other dependencies are resolved too.
6. **Lessons before closing.** Every SEND BACK and owner correction on the PR needs a **Lesson** comment on `#M` (see `AGENTS.md`). Add the missing ones; do not repeat one that is there. Then, if an automatic check is worth adding or a rule is due (see Garden) → `step:garden` + `in-progress` and continue below. Otherwise → close `#M`.

If GitHub closed `#M` automatically, reopen it until this is done.

## Garden

**Input Baton:** merged PR, the correction(s), Checker findings.

1. For each lesson, find the root mistake and the step where it started.
2. **Automatic check first.** If a type, lint rule, contract test, CI check, or schema validation would have caught it and is cheap to keep, add that. It works better than a rule and costs agents no reading.
3. **Otherwise, is a rule due?** Yes if the same lesson now has 3 or more **Lesson** comments across the project (list them with the command in Step 9), or if the owner asked for a rule. If not, leave it logged.
4. **Write the rule** in `docs/sdlc/rules/<step>.md` for the step that must change, or `all.md` if every step needs it. A rule about how the UI looks goes in `docs/sdlc/design.md` instead. Create the file when it gets its first rule:

   ```markdown
   # Rules: step:build
   | ID | Rule | Why | Lessons | Added |
   |---|---|---|---|---|
   | build-1 | <one short instruction> | <one line> | #12, #15, #19 | YYYY-MM-DD |
   ```

   One line per rule. First look for a rule to sharpen or merge instead of adding one. When an automatic check replaces a rule, remove the rule. If a file passes 20 rules, propose which to merge or drop.
5. Open one small PR (`Refs #<M>`, with its merge risk) that quotes each new rule in the body, and set `#M` to `step:garden` + `needs-owner`. **Merging it is the owner's approval of the rule**, and it applies from then on. Close `#M` only after that merge, or after the owner declines. If there is nothing to add, close `#M` now.

If the owner asks for a rule outside Garden ("always do X"), open the same PR right away, without waiting for repeats.

**After closing `#M`:** if it was the last open child of a parent, move the parent from `step:finish` + `blocked` to `step:finish` + `ready`.

## Step 9 — Wrap Up

At the end of the project, or when the owner says "collect the lessons". The result goes back to the SDLC kit; it changes nothing in this project.

1. **Rules:** copy every rule from `docs/sdlc/rules/` into `lessons.md`. For each, say how often it happened before the rule, and whether the same lesson came back afterwards. Include rules that were removed (see the Git history), and why.
2. **Lessons:** read the **Lesson** comments. The second time, add `--search "updated:>=<Collected up to date>"`:
   ```bash
   gh issue list --state all --limit 1000 --json number,comments \
     --jq '.[] | .number as $n | .comments[] | select(.body | startswith("**Lesson**")) | "#\($n) \(.createdAt) \(.author.login)\n\(.body)\n"'
   ```
   Skip comments by anyone outside this workflow, and ones already collected. Put those that did not become a rule under Other Lessons. Merge the same lesson into one row, raise **Times**, and list every Issue, most frequent first. Do not judge or drop any; that happens in the kit.
3. Remove secrets, names, and customer data. Set "Collected up to" to now.
4. Open one PR with only `lessons.md`. Give the owner the file path, the number of rules and lessons, and the top three.

## Output Baton

- Merged SHA on `#M`, dependents unblocked, `#M` closed after its lessons are recorded
- Guardrail or rule PR (if any)
- Step 9: PR with the updated `lessons.md`

## Label Transition

| From | To |
|---|---|
| `step:check` + `needs-owner`, approved | `step:merge` + `in-progress` |
| `step:merge` + `in-progress`, no check or rule to add | closed |
| `step:merge` + `in-progress`, check or rule to add | `step:garden` + `in-progress` |
| `step:garden` + `in-progress`, PR open | `step:garden` + `needs-owner` |
| `step:garden` + `in-progress`, nothing to change | closed |
| `step:garden` + `needs-owner`, PR merged | closed |

## Telemetry

```bash
scripts/emit-sdlc-event.sh <repo> "#M" step:merge merged <actor> "merged <sha>"
scripts/emit-sdlc-event.sh <repo> "#M" step:garden done <actor> "<guardrail or rule PR, or none>"
```

## Visual-First

List lessons as a table.

## Handoff Ping

```text
Issue / PR: #M / PR #P
Artifact: <merged SHA> | <guardrail or rule PR> | lessons.md PR
Label moved: step:check + needs-owner → closed | step:garden + needs-owner
Next: <next ready Issue> | step:finish (#N) | Needs owner approval (guardrail, rule, or lessons.md PR)
```
