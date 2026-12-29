---
name: sdlc-build
description: Step 5 of the SDLC workflow. Claim one ready build Issue, implement strictly within the spec in the Issue body, test first, prove the root cause before fixing a bug, run the repo verification commands, and open a PR with real evidence. Never merges. Also investigates bugs in step:plan.
---

# sdlc-build — Step 5: Build

```mermaid
flowchart TD
    R["Issue #M<br/>step:build + ready"] --> CL["Claim: ready → in-progress"]
    CL --> SP{"Spec right and complete?"}
    SP -- "no" --> PL["Spec Problem comment<br/>→ step:plan + ready"]
    SP -- "yes" --> BUG{"Bug?"}
    BUG -- "yes" --> RC["Reproduce, prove root cause"]
    BUG -- "no" --> T1
    RC --> T1["Write a failing test"]
    T1 --> C["Code until it passes"]
    C -- "next behavior" --> T1
    C --> V["Run all verification commands"]
    V --> PR["PR: Refs #M + SHA + evidence<br/>→ step:check + ready"]
```

## Input Baton

- Issue `#M` labeled `step:build` + `ready`. **Its body is the spec.** For `size:small`, that is the Goal, Non-Goals, Done Criteria, and Context.
- `AGENTS.md` (commands, branch naming, hard limits), and the project's coding standards if it has any. The Checker reviews the code against them.
- On rework: the Checker's `SEND BACK` review with repro steps.

## Steps

1. **Claim** `#M` as described in `AGENTS.md`. If another agent's current claim is earlier, back off.
2. Work in your own copy (a worktree or separate clone), on branch `sdlc/issue-<M>-<short-slug>` from the up-to-date default branch. If the branch already exists on GitHub, continue from it.
3. **Read the whole spec before coding.** If it is wrong, contradictory, or missing something you would have to guess, see "Spec Problem" below.
4. **Bugs:** follow "Bugs" below before changing product code.
5. **Test first**, one behavior at a time:
   1. Write a test for the behavior and run it. It must fail, and because the behavior is missing, not because of a typo or setup error. If it passes at once, it proves nothing; fix the test.
   2. Commit the failing test on its own, so the Checker can see it came first.
   3. Write only the code needed to make it pass, run it again, and commit.
   4. Tidy up while the tests stay green.

   Put tests at the entry points the spec names; they are already approved, so do not stop to ask the owner. If it names none, use the most public one that shows the behavior. Take expected results from the spec or a worked example, never by repeating the code's own calculation. Test real behavior; mock only what you cannot run.

   **There are no exceptions in Build**, however small or urgent the change. Only a prototype skips this, and it is never merged. If you wrote code before its test, remove that code and start from the test. Two cases have no new behavior to test first; name them in the PR:
   - **Refactors and renames:** make sure passing tests cover the code before you touch it, and keep them passing.
   - **Nothing that behaves:** docs, pure styling, generated files, and setting up the test runner itself. Configuration that changes what the product does is behavior, so it gets a test.
6. Implement **only** what is in scope. Push your branch at least after each finished behavior, so nothing is lost if you stop.
7. Run every verification command in `AGENTS.md`, fresh, on the final commit. Record real output. Never fabricate or edit results.
8. For UI changes, build what `ui-spec.md` and `docs/sdlc/design.md` say, and copy exact values and wording from `preview.html`. Do not restyle it or start a new design. Then capture before/after screenshots for each state in the UI spec and compare against `preview.html`.
9. If the spec lists fault scenarios, run them live (non-mock) in the safe environment it names, never against production, and record evidence. If there is no safe environment, say so in the PR instead of running them.
10. Open a PR with:
    - `Refs #<M>`. Do **not** write `Closes`, `Fixes`, or `Resolves`: the Issue must stay open until its lessons are recorded.
    - Head SHA
    - Test-first table: behavior → test → failure output before → pass output after
    - Result of each verification command
    - Root cause (bugs), fault-test evidence, and before/after screenshots, where they apply
    - **Merge risk**: easy to undo or not, and how; what it could break and for whom. Deleting or converting data, public API changes, and sent messages are hard to undo.
    - Checklist of the spec's Done Criteria
11. **Never merge.** Move `#M` to `step:check` + `ready`.

## Rework After SEND BACK

Work in a fresh session: the review, the spec, and the branch hold all you need. Reproduce each blocker first, commit a test that fails because of it, then fix it. A code review blocker that does not change behavior needs no new test; keep the existing ones green. Leave a **Lesson** comment on the Issue (see `AGENTS.md`). Push to the same PR and update its evidence and head SHA. If you think a blocker is wrong, reply with proof instead of changing code to please the Checker.

## Spec Problem

Do not guess and do not redesign. Push what you have, then comment on `#M`:

```markdown
**Spec Problem**
- What the spec says: <quote>
- What is wrong or missing: <evidence, e.g. file and behavior>
- Suggested correction: <if you have one>
```

Move `#M` to `step:plan` + `ready`. The Architect corrects it and sends it back.

## Bugs

No fix before the root cause is proven. A fix that only hides the symptom is a failed fix.

1. **Reproduce** it reliably. Record exact steps, environment, observed vs expected, and logs or screenshots. If you cannot, say what you tried and set `needs-owner`, keeping the step label.
2. **Trace it back** from the symptom to where the wrong value or behavior first appears. Check recent changes, and compare with similar code that works.
3. **Prove it.** State one theory, then test it with the smallest experiment. If it is wrong, form a new theory; do not stack fixes. After 3 failed theories, set `needs-owner` with what you learned.

   **If the cause is not obvious after step 2, or the bug is flaky or a slowdown,** open the `diagnosing-bugs` skill and use it for steps 1-3. If your tool does not list it, read `~/.agents/skills/diagnosing-bugs/SKILL.md`. If it is not installed, follow `AGENTS.md`. Where it differs, this workflow wins:

   | Topic | Follow |
   |---|---|
   | Fixing (its Phase 5) | Step 5 below. It allows a fix without a test when no good place for one exists; here that is a Spec Problem, not an exception |
   | Its list of theories | Put it in the Issue and go on; do not wait for the owner |
   | Production | Never add logging or test there. Ask the owner for logs with secrets and customer data removed |
   | `GLOSSARY.md` and ADRs | `docs/sdlc/glossary.md` and `docs/sdlc/decisions.md` |
4. Comment on the Issue:

   ```markdown
   **Root Cause**
   - Repro: <steps>
   - Cause: <where and why it goes wrong>
   - Proof: <experiment and result>
   - Also affected: <other places with the same cause, or none>
   ```

5. In `step:plan`, stop here and follow "Bugs" in `sdlc-plan`. In `step:build`, write a test that reproduces the bug, watch it fail, then fix the cause.

## Output Baton

- PR `#P` with `Refs #<M>`, head SHA, and evidence.
- Issue `#M` labeled `step:check` + `ready`.

## Label Transition

| From | To |
|---|---|
| `step:build` + `ready` | `step:build` + `in-progress` |
| `step:build` + `in-progress` | `step:check` + `ready` |
| `step:build` + `in-progress`, spec problem or work outgrew its size | `step:plan` + `ready` |
| `step:build` + `in-progress`, bug not reproduced or cause not found | `step:build` + `needs-owner` |

## Telemetry

```bash
scripts/emit-sdlc-event.sh <repo> "#M" step:build done <actor> "PR #P opened @ <sha>"
```

## Visual-First

PR body uses tables (test-first evidence, command → pass/fail) and before/after screenshots rather than prose.

## Handoff Ping

```text
Issue / PR: #M / PR #P
Artifact: <PR URL> @ <head SHA>
Label moved: step:build + in-progress → step:check + ready
Next: step:check (independent check)
```
