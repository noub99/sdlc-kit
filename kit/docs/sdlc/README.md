# Portable SDLC Kit

A repo-portable, agent-agnostic 9-step software workflow. GitHub Issues and repo files carry the state (the **Repo Baton**), so any agent (Claude Code, Antigravity, Orca, Grok, or you) can pick up any step cold.

- **Single source of truth:** rules live in `skills/sdlc-*/SKILL.md`.
- **Lean router:** `AGENTS.md` maps stage labels to skills.
- **One command for every move:** `scripts/sdlc` changes labels, signs comments, checks the gates, and merges.
- **Vendors check each other:** the `Vendors:` line in `AGENTS.md` lists the companies whose models work here.
- **Thin wrappers:** `.claude/agents/`, `.agents/agents/`, and `orca/` only point to the shared skills.

## Workflow, Repo Baton & Lessons

```mermaid
flowchart TD
    OWN["Owner request"] --> S1["1 Capture<br/>Issue #N + size"]
    S1 -- "small" --> S5
    S1 -- "clear" --> S3
    S1 -- "unclear" --> S2["2 Grill<br/>questions in rounds,<br/>prototype if needed, 2-3 approaches"]
    S2 --> S3["3 Plan & UI<br/>plan PR + glossary + decisions<br/>high-risk: another vendor challenges it"]
    S3 --> K1{{"Owner merges<br/>the plan PR"}}
    K1 --> S4["4 Handoff<br/>feature branch,<br/>child Issues #M, spec inside"]
    S4 --> S5["5 Build<br/>one vendor: failing tests<br/>another: the code, PR #P"]
    S5 -- "spec is wrong" --> S3
    S5 --> S6["6 Check by another vendor<br/>code review + safe tests"]
    S6 -- "SEND BACK (max 3)<br/>fix + a check that prevents it" --> S5
    S6 -- "PASS, low-risk slice" --> S7["7 Merge & Garden<br/>into the feature branch,<br/>learn, then close"]
    S6 -- "PASS, small fix or risky" --> K2{{"Owner approves<br/>the merge"}}
    K2 --> S7
    S7 -- "last slice" --> S8["8 Finish<br/>whole feature vs original goal"]
    S8 -- "gap found" --> S5
    S8 --> K4{{"Owner tries the feature,<br/>then approves it for main"}}
    S7 -- "3 repeats, or owner asks" --> K3{{"Owner approves<br/>the rule PR"}}
    K3 --> RU["docs/sdlc/rules/<br/>one file per step"]
    RU -. "next agents follow it" .-> S5
    K4 -- "project done" --> S9["9 Wrap up<br/>rules + lessons → lessons.md"]
    S9 -. "owner takes it back" .-> KIT["SDLC kit<br/>useful parts merged"]
```

**What the owner does:** answer questions in Grill, merge the plan PR, try each finished feature and approve it, approve small fixes, risky parts, and new rules, and take the lessons back to the kit.

| Size | Path |
|---|---|
| `size:small` | Capture → Build → Check → Merge |
| `size:normal` | Full path |
| `size:high-risk` (login, payments, data deletion, new uses of personal data, ...) | Full path + plan challenge + security review + your approval for each risky slice |

Each step reads the prior artifact, writes its own, moves the Issue label, and ends with the same 4-line ping:

```text
Issue / PR: #N
Artifact: <repo path or URL>
Label moved: <old> → <new>
Next: <step | Needs owner approval>
```

## Quickstart

The `sdlc-kit` skill already set up this project: the files, the GitHub repo, and the labels. Open it in your agent and say what you want to build. If `AGENTS.md` still says "Setup pending", run the skill once more first.

**See where things stand.** Ask "What is next?", or run `scripts/sdlc next`. `scripts/sdlc score` shows how well each vendor builds and checks.

**Offline projects.** If this project was set up with `--offline`, Issues, PRs, and checks are in `.git/sdlc.git` in the main folder instead of on GitHub. Ask your agent to show you one, or run `scripts/sdlc gh issue list` and `scripts/sdlc gh issue view 12 --comments`. You approve in the chat. Back up the whole folder, with its hidden `.git`: there is no other copy.

**Learning during the project.** The fix for a mistake also adds the automatic check that would have caught it. Agents leave **Lesson** comments on Issues too. After 3 repeats of something no check can catch, or when you say "make that a rule", you get a small PR with the new rule. Once you merge it, every agent on that step follows it. Each step loads only its own rules file.

**Keeping the context small.** Plan, Build, Check, and Finish each start in a fresh session. Agents open a skill only when they reach its step, and read only the past decisions related to their Issue.

**UI design.** For the first user-facing feature, you see the same screen in three directions and pick one. It is saved in `docs/sdlc/design.md`, and every later screen follows it. The designer works with [Taste Skill](https://github.com/Leonxlnx/taste-skill).

**Big ideas.** An idea too big for one plan becomes a map: one small Issue per big decision, settled one at a time. When nothing is left to decide, it is split into features that go through the normal steps.

**Things only you can do.** For accounts and API keys, an agent writes `scripts/owner-setup.sh`. It opens each page, says what to click, and saves the values in `.env` or as GitHub secrets. Never paste a secret into the chat.

**Code health check.** After every three finished features, or when you ask, an agent looks at the structure of the whole codebase and shows up to five improvements with before and after pictures. You pick; each pick becomes a normal Issue.

**Outside skills.** Four are installed once per computer by the setup skill: Taste Skill for UI design, and three [skills by Matt Pocock](https://github.com/mattpocock/skills): `diagnosing-bugs` for bugs whose cause is not obvious, `codebase-design` for the design of modules, and `wizard` for the owner setup script. The map, the health check, the look-up of outside facts, and the look back at the end also build on his ideas. If one is missing, agents show you the install command from `AGENTS.md`. For workflow steps they use no other installed skills, unless you ask for one by name.

**Test first, always.** Every behavior gets a failing test before its code, and the Checker sends back code that came first. With two or more vendors, the one that writes the tests does not write the code. Only throwaway prototypes are exempt.

**Taking it back to the kit.** At the end of the project, say **"Collect the lessons."** An agent writes every rule and lesson, and what slowed the work down, to `lessons.md`. Take that file to the SDLC kit's own repo, where the useful parts improve the workflow for every project.

**Updating this project to a newer kit.** Update the skill, then ask your agent: "Update this project with the `sdlc-kit` skill." Your commands, learned rules (`docs/sdlc/rules/`), and lessons stay.

The skill links matter: Claude Code discovers project skills in `.claude/skills/`, Antigravity in `.agents/skills/`, and Grok in both. Linking keeps one copy of each rule.

### Full-team mode

One tool runs the whole workflow end to end.

| Tool | Start | How it routes |
|---|---|---|
| Claude Code | `claude --agent dev-coordinator` | Coordinator delegates to the subagents in `.claude/agents/` |
| Antigravity | Select `dev-coordinator` (`mainAgent: true`) | Coordinator invokes the subagents in `.agents/agents/` |
| Grok | `GROK_AGENT=dev-coordinator grok`, and trust the folder when asked | Coordinator delegates to the subagents in `.claude/agents/` |
| Orca | Write to the project's coordinator bot. No bot yet? Say "Create the Orca bot with the sdlc-kit skill" in an Orca chat | The bot follows `orca/dev-coordinator.md` and starts an Orca worker for each job, from the vendor that may do it |

Tell the coordinator the request. It captures the Issue, grills you if needed, and stops at each `needs-owner` gate.

### Single-slice / multi-agent handover mode

Different tools do different steps. The repo is the baton; the coordinator (or you) only passes the ping.

```mermaid
flowchart TD
    A["Claude Code<br/>Step 3 Plan & UI<br/>plan PR"] --> K1{{"You merge it"}}
    K1 --> B["Coordinator or you<br/>Step 4 Handoff<br/>child Issues with their spec"]
    B --> T["Grok<br/>Step 5 Build<br/>failing tests"]
    T --> C["Antigravity<br/>Step 5 Build<br/>code, PR #P"]
    C --> D["Claude Code, fresh session<br/>Step 6 Check<br/>PASS / SEND BACK"]
    D --> E["Any vendor<br/>Steps 7 and 8<br/>merge, then test the whole feature"]
    E --> K2{{"You try it and approve"}}
```

To hand a step to another tool, say: **"Pick up Issue #N."** That agent reads `AGENTS.md`, finds the `step:*` label, opens the matching skill, and reads the prior artifact. Nothing from the previous chat is needed. If an agent stops halfway, its claim can be released after 24 hours without activity (`scripts/sdlc release <M>`), and another can continue.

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
| `scripts/sdlc` | Every move of the workflow. `scripts/sdlc help` lists them |
| `scripts/sdlc-local` | Stands in for GitHub in an offline project; `scripts/sdlc` calls it |
| `scripts/owner-setup.sh` | Guides you through accounts and keys. Not in the kit: created when a feature first needs one |
| `scripts/emit-sdlc-event.sh` | Reports one event to the optional war room; `scripts/sdlc` calls it |
| `.github/workflows/sdlc-checks.yml` | Runs the repo commands on GitHub for every PR. Belongs to the project; kit updates leave it alone |
| `skills/sdlc-capture/SKILL.md` | Step 1: Capture |
| `skills/sdlc-grill/SKILL.md` | Step 2: Grill |
| `skills/sdlc-plan/SKILL.md` | Step 3: Plan & UI |
| `skills/sdlc-design/SKILL.md` | UI design inside Steps 2 and 3: three directions once, then every screen in the one you picked |
| `skills/sdlc-health/SKILL.md` | Code health check, between features: suggests better structure, changes nothing |
| `skills/sdlc-handoff/SKILL.md` | Step 4: Slice & Spec |
| `skills/sdlc-build/SKILL.md` | Step 5: Build |
| `skills/sdlc-check/SKILL.md` | Step 6: Independent Check (code review + tests) |
| `skills/sdlc-garden/SKILL.md` | Steps 7 and 9: Merge & Garden, wrap up |
| `skills/sdlc-finish/SKILL.md` | Step 8: Finish the feature |
| `.claude/agents/*.md` | Claude Code and Grok subagents (6 roles) |
| `.agents/agents/*.md` | Antigravity agents (6 roles) |
| `orca/*.md` | Orca: the coordinator bot and its workers (6 roles) |

Roles: `dev-coordinator`, `dev-architect`, `ui-ux-designer`, `dev-builder`, `dev-checker`, `repo-gardener`.

## War Room (optional)

A war room shows what every agent is doing. Set its address where your agents run:

```bash
export SDLC_LIVE_URL=http://127.0.0.1:4320
export SDLC_LIVE_TOKEN=<only if it needs one>
```

`scripts/sdlc` then reports every move by HTTP POST: the Issue, its step and state, and the role, vendor, and model. Agents with the war room's MCP tool `war_room_report_event` can report with that instead, see `AGENTS.md`. Without a war room nothing is sent, and a report that fails never stops a step.
