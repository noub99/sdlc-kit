<!-- Issue body for one build slice. Fill in everything; delete lines and sections that do not apply, and this comment. -->
Depends on #<M>

Parent: #<N>
Plan: `docs/sdlc/issue-N/plan.md` · Branch: `sdlc/issue-<this Issue>-<short-slug>`, from and into `sdlc/feature-<N>`

## Goal

<what this slice delivers end to end: data → logic → UI where applicable, and why>

| # | Settled decision | Source |
|---|---|---|
| D1 | <decision> | Issue #<N> / plan.md |

Related decisions: <IDs in `docs/sdlc/decisions.md` this slice must respect, or none>

## Scope

**In scope**
- <item>

**Out of scope** (do not implement; open a new Issue instead)
- <item>

Files expected to change: `<paths>`. Files that must not change: `<paths>`.

## Contracts

```mermaid
flowchart TD
    A["<input>"] --> B["<this slice>"]
    B --> C["<output>"]
```

| Contract | Exact shape | Notes |
|---|---|---|
| <endpoint / function / event> | `<name(param: Type) -> Type>` | <errors, auth, idempotency> |

## Outside Facts and Owner Setup

- Fact: <what this slice relies on> — <link to the official source>
- Owner: <what only the owner can do> → `<VARIABLE_NAME>` in <`.env` / GitHub secret / both>

## UI

Spec: `docs/sdlc/issue-N/ui-spec.md` · Preview: `docs/sdlc/issue-N/preview.html` · Direction: `docs/sdlc/design.md`

| State | Trigger | What the user sees |
|---|---|---|
| Loading | request in flight | <...> |
| Empty | no data | <...> |
| Error | request failed | <...> |
| Success | data loaded | <...> |

Build what the preview shows, with its exact values and wording. Do not restyle it.

## Done Criteria

Each behavior needs a test that is written first, fails before the change, and passes after it. Tests go at: `<entry points approved in plan.md>`.

- [ ] <verifiable behavior> — test: `<test name>`: <input> → <expected result>
- [ ] All verification commands in `AGENTS.md` pass
- [ ] UI matches `ui-spec.md` in every listed state

## Fault Scenarios

Required if this slice touches external auth, APIs, or collectors. Real failures, not mocks, and never against production.

| # | Fault injected | Safe environment | Expected behavior |
|---|---|---|---|
| F1 | e.g. expired credential | <local / test account> | clear error, no crash, no secret in logs |
| F2 | e.g. upstream unreachable | <local / test account> | bounded retry or clean failure, UI error state |

Build it by following `skills/sdlc-build/SKILL.md`.
