# Portable SDLC Kit

A repo-portable, agent-agnostic 9-step software workflow. GitHub Issues and repo files carry the state (the **Repo Baton**), so any agent (Claude Code, Antigravity, Orca, Grok, or you) can pick up any step cold.

- **Single source of truth:** rules live in `skills/sdlc-*/SKILL.md`.
- **Lean router:** `AGENTS.md` maps stage labels to skills.
- **Thin wrappers:** `.claude/agents/`, `.agents/agents/`, and `orca/` only point to the shared skills.

## Workflow, Repo Baton & Lessons

```mermaid
flowchart TD
    OWN["Owner request"] --> S1["1 Capture<br/>Issue #N + size"]
    S1 -- "small" --> S5
    S1 -- "clear" --> S3
    S1 -- "unclear" --> S2["2 Grill<br/>questions in rounds,<br/>prototype if needed, 2-3 approaches"]
    S2 --> S3["3 Plan & UI<br/>plan PR + glossary + decisions"]
    S3 --> K1{{"Owner merges<br/>the plan PR"}}
    K1 --> S4["4 Handoff<br/>child Issues #M, spec inside"]
    S4 --> S5["5 Build<br/>failing test first, PR #P"]
    S5 -- "spec is wrong" --> S3
    S5 --> S6["6 Check by a fresh agent<br/>code review + safe tests"]
    S6 -- "SEND BACK (max 3)" --> S5
    S6 -- "PASS + merge risk" --> K2{{"Owner approves<br/>the merge"}}
    K2 --> S7["7 Merge & Garden<br/>learn, then close"]
    S7 -- "last slice" --> S8["8 Finish<br/>whole feature vs original goal"]
    S8 -- "gap found" --> S5
    S7 -- "3 repeats, or owner asks" --> K3{{"Owner approves<br/>the rule PR"}}
    K3 --> RU["docs/sdlc/rules/<br/>one file per step"]
    RU -. "next agents follow it" .-> S5
    S8 -- "project done" --> S9["9 Wrap up<br/>rules + lessons → lessons.md"]
    S9 -. "owner takes it back" .-> KIT["SDLC kit<br/>useful parts merged"]
```

**What the owner does:** answer questions in Grill, merge the plan PR, approve each merge and each new rule, and take the lessons back to the kit. Small fixes skip the plan.

| Size | Path |
|---|---|
| `size:small` | Capture → Build → Check → Merge |
| `size:normal` | Full path |
| `size:high-risk` (login, payments, data deletion, new uses of personal data, ...) | Full path + security review |

Each step reads the prior artifact, writes its own, moves the Issue label, and ends with the same 4-line ping:

```text
Issue / PR: #N
Artifact: <repo path or URL>
Label moved: <old> → <new>
Next: <step | Needs owner approval>
```

## Quickstart

The `sdlc-kit` skill already set up this project: the files, the GitHub repo, and the labels. Open it in your agent and say what you want to build. If `AGENTS.md` still says "Setup pending", run the skill once more first.

**Learning during the project.** Agents leave **Lesson** comments on Issues. After 3 repeats, or when you say "make that a rule", you get a small PR with the new rule. Once you merge it, every agent on that step follows it. Each step loads only its own rules file.

**Keeping the context small.** Plan, Build, Check, and Finish each start in a fresh session. Agents open a skill only when they reach its step, and read only the past decisions related to their Issue.

**UI design.** For the first user-facing feature, you see the same screen in three directions and pick one. It is saved in `docs/sdlc/design.md`, and every later screen follows it. The designer works with [Taste Skill](https://github.com/Leonxlnx/taste-skill).

**Outside skills.** Two are installed once per computer by the setup skill: Taste Skill for UI design, and Matt Pocock's [`diagnosing-bugs`](https://github.com/mattpocock/skills) for bugs whose cause is not obvious. If one is missing, agents show you the install command from `AGENTS.md`. For workflow steps they use no other installed skills, unless you ask for one by name.

**Test first, always.** Every behavior gets a failing test before its code, and the Checker sends back code that came first. Only throwaway prototypes are exempt.

**Taking it back to the kit.** At the end of the project, say **"Collect the lessons."** An agent writes every rule and lesson to `lessons.md`. Take that file to the SDLC kit's own repo, where the useful parts improve the workflow for every project.

**Updating this project to a newer kit.** Update the skill, then ask your agent: "Update this project with the `sdlc-kit` skill." Your commands, learned rules (`docs/sdlc/rules/`), and lessons stay.

The skill links matter: Claude Code discovers project skills in `.claude/skills/`, Antigravity in `.agents/skills/`, and Grok in both. Linking keeps one copy of each rule.

### Full-team mode

One tool runs the whole workflow end to end.

| Tool | Start | How it routes |
|---|---|---|
| Claude Code | `claude --agent dev-coordinator` | Coordinator delegates to the subagents in `.claude/agents/` |
| Antigravity | Select `dev-coordinator` (`mainAgent: true`) | Coordinator invokes the subagents in `.agents/agents/` |
| Grok | `GROK_AGENT=dev-coordinator grok`, and trust the folder when asked | Coordinator delegates to the subagents in `.claude/agents/` |
| Orca | Paste `orca/dev-coordinator.md` into the coordinator agent | Coordinator messages the agents created from `orca/*.md` |

Tell the coordinator the request. It captures the Issue, grills you if needed, and stops at each `needs-owner` gate.

### Single-slice / multi-agent handover mode

Different tools do different steps. The repo is the baton; the coordinator (or you) only passes the ping.

```mermaid
flowchart TD
    A["Claude Code<br/>Step 3 Plan & UI<br/>plan PR"] --> K1{{"You merge it"}}
    K1 --> B["Coordinator or you<br/>Step 4 Handoff<br/>child Issues with their spec"]
    B --> C["Antigravity<br/>Step 5 Build<br/>PR #P + head SHA"]
    C --> D["Fresh agent<br/>Step 6 Check<br/>PASS / SEND BACK"]
    D --> K2{{"You approve the merge"}}
```

To hand a step to another tool, say: **"Pick up Issue #N."** That agent reads `AGENTS.md`, finds the `step:*` label, opens the matching skill, and reads the prior artifact. Nothing from the previous chat is needed. If an agent stops halfway, its claim expires after 24 hours without activity and another can continue.

## File Map

| Path | Purpose |
|---|---|
| `docs/sdlc/README.md` | This overview (kept out of the root so it never replaces a project README) |
| `AGENTS.md` | Lean router and repo commands: Visual-First rule, stage router, claiming rules, commands, hard limits |
| `CLAUDE.md` | One line, `@AGENTS.md`, so Claude Code loads the router |
| `lessons.md` | Rules and lessons collected at the end, for the kit. Empty in a new project; agents do not read it while working |
| `docs/sdlc/rules/<step>.md`, `all.md` | Rules the project learned, one file per step. Not in the kit: created with the first rule |
| `docs/sdlc/glossary.md`, `docs/sdlc/decisions.md` | Shared terms and big decisions. Not in the kit: the first plan that needs one creates it |
| `docs/sdlc/design.md` | The look you picked, one page. Not in the kit: the first UI plan creates it |
| `templates/spec-template.md` | Body of each build Issue: the spec |
| `scripts/emit-sdlc-event.sh` | Optional telemetry; silent no-op unless `SDLC_LIVE_URL` is set |
| `skills/sdlc-capture/SKILL.md` | Step 1: Capture |
| `skills/sdlc-grill/SKILL.md` | Step 2: Grill |
| `skills/sdlc-plan/SKILL.md` | Step 3: Plan & UI |
| `skills/sdlc-design/SKILL.md` | UI design inside Steps 2 and 3: three directions once, then every screen in the one you picked |
| `skills/sdlc-handoff/SKILL.md` | Step 4: Slice & Spec |
| `skills/sdlc-build/SKILL.md` | Step 5: Build |
| `skills/sdlc-check/SKILL.md` | Step 6: Independent Check (code review + tests) |
| `skills/sdlc-garden/SKILL.md` | Steps 7 and 9: Merge & Garden, wrap up |
| `skills/sdlc-finish/SKILL.md` | Step 8: Finish the feature |
| `.claude/agents/*.md` | Claude Code and Grok subagents (6 roles) |
| `.agents/agents/*.md` | Antigravity agents (6 roles) |
| `orca/*.md` | Orca prompts (6 roles) |

Roles: `dev-coordinator`, `dev-architect`, `ui-ux-designer`, `dev-builder`, `dev-checker`, `repo-gardener`.

## Optional Telemetry

```bash
export SDLC_LIVE_URL=https://<your-sdlc-live-host>
export SDLC_LIVE_TOKEN=<optional bearer token>
scripts/emit-sdlc-event.sh owner/repo "#12" step:build done dev-builder "PR #15 opened"
```

Unset `SDLC_LIVE_URL` and the script exits 0 without output. A failed POST never fails a step.
