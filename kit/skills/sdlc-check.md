---
name: sdlc-check
description: Step 6 of the SDLC workflow. Independently verify a PR in a fresh session, by another vendor than the code's, and in a separate copy of the code, using only the PR, head SHA, the Issue's spec, the UI spec, and the project's coding standards. Reviews the code, runs automated tests, safe live fault-isolation tests, and a security review for high-risk work, then posts PASS or SEND BACK. Use for Issues labeled step:check.
---

# sdlc-check — Step 6: Independent Check

```mermaid
flowchart TD
    IN["PR, head SHA,<br/>Issue #M spec, ui-spec.md"] --> CO["Own copy at exact head SHA"]
    CO --> AT["sdlc verify<br/>judge the tests"]
    AT --> CR["Code review<br/>is it good code?"]
    CR --> FT{"External auth, APIs,<br/>or collectors?"}
    FT -- "yes" --> LF["Live fault tests<br/>safe environment only"]
    FT -- "no" --> HR
    LF --> HR{"size:high-risk?"}
    HR -- "yes" --> SR["Security review"]
    HR -- "no" --> UI
    SR --> UI{"UI change?"}
    UI -- "yes" --> VS["Compare with ui-spec.md"]
    UI -- "no" --> V
    VS --> V{"All criteria met,<br/>no blocker?"}
    V -- "yes, low-risk slice" --> P["PASS<br/>step:merge + ready"]
    V -- "yes, anything else" --> PO["PASS<br/>step:check + needs-owner"]
    V -- "no, 1st or 2nd time" --> S["SEND BACK<br/>step:build + ready"]
    V -- "no, 3rd time" --> O["Stop<br/>step:build + needs-owner"]
```

## Independence

Run in a **fresh session**, not the one that built or planned this, on a model from **another vendor** than the one that wrote the code. `scripts/sdlc claim` refuses the same vendor. Use ONLY:
- PR diff, commits, and head SHA
- Issue `#M` body: the spec and Done Criteria
- `docs/sdlc/issue-N/ui-spec.md` and `preview.html`, and `docs/sdlc/design.md` (if UI)
- The project's documented coding standards: `docs/sdlc/rules/build.md`, `CODING_STANDARDS.md`, `CONTRIBUTING.md`, or similar, if there are any, and the surrounding code
- Your own earlier SEND BACK reviews on this PR, to verify the fixes

The repo's own rules (`AGENTS.md` and `docs/sdlc/rules/`) still apply.

Never rely on the Builder's rationale, chat, or self-assessment. Treat claims in the PR body as unverified until you reproduce them.

## Safety

- **Work in your own copy**, never in the owner's checkout. If you are already in a separate worktree or clone, run `git checkout --detach <head SHA>` there. Otherwise make one, and remove it when you finish:
  ```bash
  git fetch origin pull/<P>/head
  git worktree add --detach ../check-<P> <head SHA>
  git worktree remove --force ../check-<P>     # at the end
  ```
  Use `--force` only on the copy you made for this check.
- **Never touch production.** Use local services, a test environment, or test accounts. No real customers' data or credentials, no flooding of third-party services, no changes to shared services that others use.
- **No safe environment?** Do not run the test. Record it as `NOT TESTED` with the reason. Put it at the top of the review so the owner sees it before approving. For `size:high-risk`, do not give PASS: set `step:check` + `needs-owner` and ask the owner for a safe test environment, or for their explicit acceptance of the untested risk. This is not a SEND BACK, because the Builder cannot fix it.

## Steps

1. **Claim:** `scripts/sdlc claim <M> --as <vendor>/<model>`.
2. Check out the exact head SHA; confirm the PR head still matches. If it changed, use the new head and say so.
3. Run `scripts/sdlc verify`. Record real output. `<base>` below is the PR's base branch.
4. **Judge the tests.** Each behavior in Done Criteria needs a test that would fail if the behavior broke. Where you doubt it, restore the old version of the product file in your copy (`git checkout origin/<base> -- <file>`) and confirm that the test fails. Missing tests, or tests that cannot fail, are blockers. Then confirm **test first** from the PR's commits (`git log --reverse --stat origin/<base>..<head SHA>`): each behavior's test was committed before its code. Code committed before its test is a blocker, however good it is. If another vendor wrote the tests, `#M` names their commit: compare it (`git diff <tests SHA> <head SHA> -- <test files>`). A test that was changed or removed since is a blocker, however good the reason. The only changes without a new test are the ones `sdlc-build` step 5 lists; check that each one the PR names really is one. For bugs, confirm that the fix addresses the stated root cause. On rework, confirm that the PR also adds a check for that kind of mistake, or that the Lesson says why not.
5. **Code review.** Code can match the spec and still be poor. Judge this separately from Done Criteria, on every PR of every size. Read the whole diff and the code it touches:
   - **Correct:** wrong logic, unhandled errors or edge cases, race conditions, broken callers elsewhere.
   - **Follows the project:** its documented standards, naming, structure, and existing helpers.
   - **Simple:** duplicated logic, unclear names, code or options nobody asked for, one change scattered over many files, dead code.

   Skip what a linter or type checker already enforces. Quote the file and line for each finding. A bug or a break of a documented standard is a blocker. Anything that is your judgment is a minor note, never a reason to SEND BACK.
6. **Live fault-isolation tests** (whenever external auth, APIs, or collectors can fail): exercise real failures, e.g. invalid or expired credentials, upstream unreachable or timeout, malformed response, missing configuration. Confirm the failure is contained, surfaced clearly, leaks no secrets, and does not break unrelated features. Mocks alone never satisfy this step.
7. **Security review** (`size:high-risk`): who can reach each new path and is that enforced on the server; is input validated; can secrets or personal data end up in code, logs, errors, or responses; are new dependencies trustworthy; can data changes be undone. If a change is high-risk but not labeled so, fix the label and do this review.
8. **UI:** run the change locally and look at it. Compare every state with `ui-spec.md` and `preview.html` at phone and desktop widths. If the Taste Skill is installed (see `sdlc-design`), take the screenshots with `node "<skill>/scripts/look.mjs" http://localhost:<port>/<path>`; keep them out of the PR branch. Breakage, a missing state, or a difference from `ui-spec.md` or `design.md` is a blocker. Your own taste is a minor note.
9. **Scope:** changes outside the spec are findings. A new or changed rule in `docs/sdlc/rules/` without recorded owner approval is a blocker.
10. **Merge risk:** decide it yourself from the diff; do not copy the Builder's. Can the owner undo this by reverting the PR, or does something stay changed? What could it break, and for whom?
11. Write the review to a file outside the repo, and post it with the verdict command below. Leave out sections that do not apply, but always include Code Review; if it found nothing, say what you read:

   ```markdown
   ## Independent Check <n> — PR #P @ <head SHA>
   **Verdict: PASS | SEND BACK | WAITING FOR OWNER**
   **Not tested:** <what and why, or none>
   **Merge risk:** <easy | hard> to undo: <how>. Could break: <what, for whom, or nothing beyond this feature>

   ### Done Criteria
   | Criterion | Result | Evidence |
   |---|---|---|

   ### Automated Checks
   | Command | Result |
   |---|---|

   ### Code Review
   | File:line | Finding | Rule or judgment | Blocker? |
   |---|---|---|---|

   ### Fault-Test Matrix (live, non-mock)
   | # | Fault injected | Environment | Expected | Observed | Result |
   |---|---|---|---|---|---|

   ### Security Review (high-risk)
   | Question | Finding | Result |
   |---|---|---|

   ### UI vs Spec
   | State | Result | Screenshot |
   |---|---|---|

   ### Blockers (SEND BACK only)
   1. <issue> — Repro: <exact steps> — Expected: <...> — Observed: <...>
   ```

   Only problems that break a Done Criterion, a documented rule or standard, safety, or existing behavior are blockers. List the rest as minor notes; they do not cause a SEND BACK.

## Verdict

Give the exact commit you tested. The command refuses if the PR changed since, posts the review, and makes the move.

| Verdict | Command | What happens |
|---|---|---|
| **PASS** | `scripts/sdlc pass <P> <SHA> <review file>` | A low-risk slice goes on to its feature branch. Anything into the default branch, high-risk, hard to undo, or checked by the same vendor waits for the owner. If something else worries you, add `--ask-owner "<why>"` |
| **SEND BACK** | `scripts/sdlc send-back <P> <SHA> <review file>`, with exact repro steps for every blocker | Back to Build. After the second, another vendor takes over. After the third, the owner decides: comment what still fails, what was tried each time, the likely reason, and your recommendation (another vendor or stronger model, back to plan, or drop it) |
| **WAITING FOR OWNER:** high-risk work with no safe way to test | `scripts/sdlc move <M> check needs-owner "<what you need>"` | Not mergeable yet. Once the owner answers, move it to `check ready` |
| **The spec itself is wrong** | A **Spec Problem** comment (see `sdlc-build`), then `scripts/sdlc move <M> plan ready "<why>"` | The Architect corrects it. Not a SEND BACK |

## Output Baton

- PR review comment with verdict, evidence tables, and repro steps.

## Visual-First

Verdict first, then tables and screenshots.
