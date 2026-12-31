---
name: sdlc-build
description: Step 5 of the SDLC workflow. Claim one ready build Issue, and write its failing tests or the code that makes them pass, strictly within the spec in the Issue body. Prove the root cause before fixing a bug, run the repo verification commands on a clean copy, and open a PR with real evidence. Never merges. Also investigates bugs in step:plan.
---

# sdlc-build — Step 5: Build

```mermaid
flowchart TD
    R["Issue #M<br/>step:build + ready"] --> CL["Claim: it names your job"]
    CL --> SP{"Spec right and complete?"}
    SP -- "no" --> PL["Spec Problem comment<br/>→ step:plan + ready"]
    SP -- "yes" --> J{"Your job?"}
    J -- "tests" --> T["Vendor 1: a failing test<br/>for every Done Criterion"]
    T --> C
    J -- "code" --> C["Vendor 2: code until<br/>each test passes"]
    J -- "both (small fixes)" --> TF["Failing test, then code,<br/>one behavior at a time"]
    J -- "rework" --> RW["Failing test per blocker, fix,<br/>and a check that prevents it"]
    C --> V["sdlc verify<br/>on a clean copy"]
    TF --> V
    RW --> V
    V --> PR["PR: Refs #M + SHA + evidence<br/>→ step:check + ready"]
```

## Input Baton

- Issue `#M` labeled `step:build` + `ready`. **Its body is the spec.** For `size:small`, that is the Goal, Non-Goals, Done Criteria, and Context.
- `AGENTS.md` (commands, branch naming, hard limits), and the project's coding standards if it has any. The Checker reviews the code against them.
- On rework: the Checker's `SEND BACK` review with repro steps.

## Steps

1. **Claim:** `scripts/sdlc claim <M> --as <vendor>/<model>`. It names your job (see "Who Writes What") and the branch to start from.
2. Work in your own copy (a worktree or separate clone), on branch `sdlc/issue-<M>-<short-slug>`. If that branch already exists on GitHub, continue from it. Otherwise start it from the up-to-date `sdlc/feature-<N>` if the Issue says `Parent: #N`, or from the default branch if not.
3. **Read the whole spec before coding.** If it is wrong, contradictory, or missing something you would have to guess, see "Spec Problem" below.
4. **Bugs:** follow "Bugs" below before changing product code. **Something only the owner can do**, such as an account or API key: follow "Owner Setup" below.
5. **Test first**, one behavior at a time, for the parts that are your job:
   1. Write a test for the behavior and run it. It must fail, and because the behavior is missing, not because of a typo or setup error. If it passes at once, it proves nothing; fix the test.
   2. Commit the failing test on its own, so the Checker can see it came first.
   3. Write only the code needed to make it pass, run it again, and commit.
   4. Tidy up while the tests stay green.

   Put tests at the entry points the spec names; they are already approved, so do not stop to ask the owner. If it names none, use the most public one that shows the behavior. Take expected results from the spec or a worked example, never by repeating the code's own calculation. Test real behavior; mock only what you cannot run.

   **There are no exceptions in Build**, however small or urgent the change. Only a prototype skips this, and it is never merged. If you wrote code before its test, remove that code and start from the test. Two cases have no new behavior to test first; name them in the PR:
   - **Refactors and renames:** make sure passing tests cover the code before you touch it, and keep them passing.
   - **Nothing that behaves:** docs, pure styling, generated files, and setting up the test runner itself. Configuration that changes what the product does is behavior, so it gets a test.
6. Implement **only** what is in scope. Push your branch after each finished behavior, so nothing is lost if you stop, and run `scripts/sdlc progress <M> "<what works now>"`.
7. Run `scripts/sdlc verify` on the final commit. It uses a clean copy, so leftovers of your own builds cannot hide a failure. Record real output. Never fabricate or edit results. If this PR adds a command or a tool, also set it up in `.github/workflows/sdlc-checks.yml`.
8. For UI changes, build what `ui-spec.md` and `docs/sdlc/design.md` say, and copy exact values and wording from `preview.html`. Do not restyle it or start a new design. Then capture before/after screenshots for each state in the UI spec and compare against `preview.html`.
9. If the spec lists fault scenarios, run them live (non-mock) in the safe environment it names, never against production, and record evidence. If there is no safe environment, say so in the PR instead of running them.
10. Open a PR into the branch you started from, with:
    - `Refs #<M>`. Do **not** write `Closes`, `Fixes`, or `Resolves`: the Issue must stay open until its lessons are recorded.
    - Head SHA
    - Test-first table: behavior → test → who wrote it → failure output before → pass output after
    - Result of each verification command
    - Root cause (bugs), fault-test evidence, and before/after screenshots, where they apply
    - **Merge risk**: easy to undo or not, and how; what it could break and for whom. Deleting or converting data, public API changes, and sent messages are hard to undo.
    - Checklist of the spec's Done Criteria
11. **Never merge.** Hand it over: `scripts/sdlc submit <M> <P> --as <vendor>/<model>`.

## Who Writes What

Whoever writes both the test and the code can misread the spec twice in the same way. So, when the project has two or more vendors, one writes the tests of a `size:normal` or `size:high-risk` Issue and another writes the code. `scripts/sdlc claim` names your job:

| Job | Do |
|---|---|
| **tests** | A failing test for every Done Criterion, from the spec alone, and nothing else. If the tests cannot even start without a function or type that is missing, add it from the spec's Contracts, empty, so that it only fails with "not implemented". Commit, push, and comment a table on `#M`: criterion → test → failure output. Then `scripts/sdlc tests <M>`. No PR yet |
| **code** | Make those tests pass, one at a time. Never change or remove one. If a behavior has no test, write that failing test first |
| **both** | Steps 1-11, alone: a small fix, or a project with one vendor |
| **rework** | See "Rework After SEND BACK" |

- **A test contradicts the spec?** Do not bend the code to it. Comment the test and the line of the spec, then `scripts/sdlc move <M> build ready "<which test, and why>" --tests-again`.
- **Nothing in the Issue behaves** (see step 5)? Do the work, and use `scripts/sdlc submit <M> <P> --no-tests "<why>"`.

## Rework After SEND BACK

Work in a fresh session: the review, the spec, and the branch hold all you need. Reproduce each blocker first, commit a test that fails because of it, then fix it. A code review blocker that does not change behavior needs no new test; keep the existing ones green.

**Then prevent the whole kind of mistake, in the same PR.** Ask what cheap automatic check would have caught it anywhere in this project: a type, a lint rule, a test that covers every route instead of one, a step in `.github/workflows/sdlc-checks.yml`. Add it, and show that it fails on the old code. If there is none, or it is too big for this PR, say so in the Lesson; Garden decides what to do.

Leave a **Lesson** comment on the Issue (see `AGENTS.md`). Push to the same PR, update its evidence and head SHA, and `submit` it again. If you think a blocker is wrong, reply with proof instead of changing code to please the Checker.

## Spec Problem

Do not guess and do not redesign. Push what you have, then comment on `#M`:

```markdown
**Spec Problem**
- What the spec says: <quote>
- What is wrong or missing: <evidence, e.g. file and behavior>
- Suggested correction: <if you have one>
```

Then `scripts/sdlc move <M> plan ready "Spec Problem: <one line>"`. The Architect corrects it and sends it back.

## Owner Setup

For accounts, API keys, and secrets that only the owner can get. Whoever writes the code does this first, because the owner may need time. Tests must not need these values.

1. See what is already there, by name only: `grep -o '^[A-Za-z0-9_]*=' .env` in the project's main folder, and `gh secret list` (not in an offline project). If nothing is missing, go on with the code.
2. Open the `wizard` skill and write `scripts/owner-setup.sh` with it: a script that opens each page, says what to click, and saves what the owner pastes. If the script exists, add your stages to it. If your tool does not list the skill, read `~/.agents/skills/wizard/SKILL.md`. If it is not installed, follow `AGENTS.md`. Where it differs, this workflow wins:

   | Topic | Follow |
   |---|---|
   | Confirming the stages with the owner | The merged plan did that. For `size:small`, the Issue did |
   | Where the script goes | Commit it with your PR, so it also works on the next computer. It never contains a value |
   | Where `.env` goes | The project's main folder, not your worktree. It is never committed |
   | Clicks you are not sure about | Check the service's official docs. Do not invent steps |
3. Push, then `scripts/sdlc move <M> build needs-owner "Run this: cd <main folder> && bash <your copy>/scripts/owner-setup.sh"`.
4. The owner says it is done: check the names again as in step 1, `scripts/sdlc move <M> build ready "Owner setup done"`, claim it, and go on.

**Never ask the owner to paste a secret into chat, an Issue, or a PR, and never print one.** If one shows up there, tell the owner to replace it.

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

- Job "tests": pushed failing tests, `#M` back at `step:build` + `ready` for another vendor.
- Otherwise: PR `#P` with `Refs #<M>`, head SHA, and evidence; `#M` at `step:check` + `ready`.

## Moves

| When | Command |
|---|---|
| Failing tests are pushed | `scripts/sdlc tests <M>` |
| PR is ready | `scripts/sdlc submit <M> <P>` |
| Spec problem, or the work outgrew its size | `scripts/sdlc move <M> plan ready "<why>"` |
| Only the owner can set something up | `scripts/sdlc move <M> build needs-owner "<the command to run>"` |
| Bug not reproduced, or cause not found | `scripts/sdlc move <M> build needs-owner "<what you tried>"` |

## Visual-First

PR body uses tables (test-first evidence, command → pass/fail) and before/after screenshots rather than prose.
