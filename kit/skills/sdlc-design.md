---
name: sdlc-design
description: UI design inside Steps 2 and 3 of the SDLC workflow. Once per project, show the owner three real directions and record the one they pick in docs/sdlc/design.md. For each user-facing Issue, produce ui-spec.md and preview.html in that direction. Works with the design-taste-frontend skill (Taste Skill). Use for user-facing work in step:grill or step:plan.
---

# sdlc-design — UI Design

```mermaid
flowchart TD
    U["User-facing Issue"] --> D{"docs/sdlc/design.md<br/>exists?"}
    D -- "no" --> R["Grill: ask for references,<br/>likes and dislikes"]
    R --> T["Same screen in<br/>3 different directions"]
    T --> O{{"Owner picks one,<br/>or mixes"}}
    O --> P
    D -- "yes" --> P["Plan: ui-spec.md + preview.html<br/>in that direction"]
    P --> L["Look at screenshots<br/>at 5 widths, fix the weakest"]
    L -- "not good enough" --> P
    L --> PR["Plan PR"]
```

## Taste Skill

Open the `design-taste-frontend` skill before designing. If your tool does not list it, read `~/.agents/skills/design-taste-frontend/SKILL.md`; `<skill>` below is that folder.

**Not installed?** Stop and remind the owner, as `AGENTS.md` says. If they tell you to go on without it, say so in the plan PR.

It supplies the craft. This workflow decides what gets built, so where they differ:

| Topic | Follow |
|---|---|
| What to build | The Issue's scope and Done Criteria. Ignore its quota of eight sections |
| Style, once `design.md` exists | `design.md`. Do not draw a new style for a new feature |
| What to deliver | The files named below. Its working files stay in `.taste-skill/`, never committed |
| Its older kit (`references/kit.md`, `start.mjs`, `gate.mjs`) | Do not use it. It copies over 100 MB into the project |
| Facts, numbers, names | Only real ones from the Issue. Label samples as samples |

## Direction: Once per Project, in Grill

Skip this if `docs/sdlc/design.md` exists. If the product already has a UI the owner wants to keep, write `design.md` from that UI instead of offering new directions.

1. **Ask for taste in a normal Grill round:** 2-3 sites or apps they like and what they like about each, anything they never want to see, and existing brand assets (logo, colors, fonts, photos). "No references" is a fine answer.
2. **Shortlist.** From the project folder, list the directions that fit, then pick three that differ in layout, type, **and** color, not one layout in three colors:
   ```bash
   node "<skill>/scripts/style.mjs" <site|product|place|portfolio|software|dashboard> "<who uses it, distinctive facts, main action>"
   ```
   Run it again with `--from <id> --start --type` for each pick, to get its layout and fonts. Use `dashboard` for a tool people work in and `software` for a page that sells one. Leave out private names and data.
3. **Make them real.** The script gives layouts with empty boxes, which nobody can judge. Show the same important screen three times, filled in with believable content, the direction's type and color, at desktop and phone widths, in one HTML file with an A / B / C switch at the top. The main action works. No other states or screens yet.
4. **Check them yourself first** (see "Look Before You Deliver"). Replace a direction that looks generic or too close to another.
5. **Let the owner choose.** Follow "Prototype" in `sdlc-grill` for the branch, comment, and labels. Name each direction, say in one line what it is good at and what it gives up, and recommend one. They can pick, mix ("A's layout, C's color"), or reject all three; then ask what is wrong and try once more.
6. Record the choice as a Settled Decision, with what they liked and disliked in their own words. The plan PR adds `docs/sdlc/design.md`.

### `docs/sdlc/design.md`

One page. Exact values, because later agents build from this without seeing the prototype:

```markdown
# Design Direction
**In one sentence:** <what it feels like, and why it fits these users>
**Owner's taste:** likes <...>; never <...>

| Part | Rule |
|---|---|
| Type | <families, sizes, weights, and where each is used> |
| Color | <role: value, for background, text, action, status> |
| Layout | <grid, density, spacing steps, how it changes on a phone> |
| Shapes | <corners, borders, shadows, icons> |
| Components | <buttons, forms, tables, navigation> |
| Motion | <what moves and why, or none> |
| Words | <tone, label style> |
```

It is a standard like any other: later UI follows it, and the Checker holds the PR to it. When the owner says something about the look that should last ("never use red buttons"), it goes here in a plan or rule PR, not in a rules file.

## UI Track: Every User-Facing Issue, in Plan

1. Read the Issue, `design.md`, `plan.md` if it is there, and the existing screens around this one. Reuse what exists before adding a component.
2. If the change cannot fit the direction, say so in the plan PR and propose the change to `design.md`. Never drift quietly.
3. Produce both, in `docs/sdlc/issue-N/`:
   - **`preview.html`**: one standalone file (inline CSS, JS, and fonts; no build step) with realistic content, showing layout and every state (loading, empty, error, success) at phone and desktop widths. The main action works.
   - **`ui-spec.md`**: plain Markdown an agent can build from without rendering HTML: layout, components, exact type, color, and spacing values, states table, interactions, final wording, and accessibility (keyboard order, focus, contrast, labels).
4. Look at it, fix it, then deliver.

## Look Before You Deliver

Never judge a design from its code. From the project folder, with Node 22+ and Chrome or Edge:

```bash
node "<skill>/scripts/look.mjs" docs/sdlc/issue-N/preview.html --kind <kind>
```

"No findings" only means that nothing is technically broken; it does not see a line drawn through a word. So open `.taste-skill/look/overview.jpg` and the single screenshots, and answer:

- Would the owner know in three seconds what this screen is for and what to do next?
- Could this belong to any other product? If yes, what here comes only from this one?
- Which width or state is weakest? Fix that one, then look again.
- Any default AI look left: card trios, pill badges, pastel or purple gradients, glow, eyebrow labels, uppercase mono labels, decorative numbers, a shadow on everything?

Fix every breakage it reports. For UI work, copy the final `overview.jpg` to `docs/sdlc/issue-N/preview.jpg`, so the owner can see the design in the PR without downloading anything. If the script cannot run, take the screenshots another way and say so.

## Hands Over

- **Direction:** Settled Decision on `#N`, then `docs/sdlc/design.md` in the plan PR.
- **UI track:** `ui-spec.md`, `preview.html`, and `preview.jpg` in the plan PR. Labels, PR, and ping: see `sdlc-plan`.

## Label Transition

None of its own. It runs inside `step:grill` and `step:plan`.

## Telemetry

Covered by the step it runs in.
