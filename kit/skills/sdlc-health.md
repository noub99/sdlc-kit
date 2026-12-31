---
name: sdlc-health
description: Occasional code health check in the SDLC workflow. Look at the whole codebase for structure that makes changes slow or risky, show the owner up to five improvements with before and after pictures, and turn the ones they pick into normal Issues. Use when the owner asks to check or clean up the code's structure, and for Issues that say "Type: health check".
---

# sdlc-health — Code Health Check

Check looks at one PR at a time. This looks at the whole, because many good small PRs by different agents can still add up to code that is hard to change. It only suggests; it changes no code.

```mermaid
flowchart TD
    A{{"Owner asks, or agrees<br/>after a finished feature"}} --> I["Issue: Code health check<br/>step:grill + ready"]
    I --> S["Scan the parts<br/>that change most"]
    S --> C["Comment: up to 5 improvements,<br/>before and after"]
    C --> O{{"Owner picks"}}
    O -- "one or more" --> N["One normal Issue each<br/>step:plan + ready"]
    O -- "none" --> X["Close, with the reason"]
    N --> X
```

## Start

Write a body with `Type: health check` and, if the owner named one, the area to look at. Then `scripts/sdlc new normal grill ready "Code health check <YYYY-MM-DD>" <file>`. The Dev Architect claims it, in a fresh session.

## Steps

1. **Claim:** `scripts/sdlc claim <N> --as <vendor>/<model>`.
2. **Read** `docs/sdlc/glossary.md`, all of `docs/sdlc/decisions.md`, and the answers of earlier health checks: `scripts/sdlc gh issue list --state closed --search '"Code health check" in:title'`. Do not suggest again what the owner turned down for a reason that still holds.
3. **Choose where to look.** Better structure pays off where code keeps changing, so start with the files that change most, unless the owner named an area:
   ```bash
   git log --since="3 months ago" --name-only --format= | sort | uniq -c | sort -rn | head -30
   ```
4. **Look for friction**, using the words of the `codebase-design` skill (see "Module Design" in `sdlc-plan`):
   - To understand one thing, you must jump between many small files.
   - Using a module is about as hard as writing it yourself. Imagine deleting it: if nothing gets harder, it was not earning its place.
   - Several modules know each other's insides, so one change touches all of them.
   - The same rule is written in several places, perhaps by different vendors.
   - A part has no tests, or can only be tested by reaching inside it.
5. **Prove each one** with files and a real change from the Git history that it made harder. No example, no suggestion. Finding nothing worth doing is a good result; say so.
6. **Comment on `#N`**, best first, at most five:

   ~~~markdown
   ### 1. <name in plain words> — Strong | Worth a look
   **Problem:** <what is hard today, and the change that showed it>
   **Better:** <what would change, in plain words>
   **You get:** <what becomes faster or safer>. **Costs:** <small | medium | large>, **risk:** <what could break>
   **Files:** <paths>

   ```mermaid
   flowchart TD
       subgraph Before
           ...
       end
       subgraph After
           ...
       end
   ```
   ~~~

   Mark one that goes against a row in `decisions.md`, and say why it is worth reopening. End with the one you would do first. Then `scripts/sdlc move <N> grill needs-owner "Pick the improvements you want, or none"`.
7. **The owner picks.** Create one Issue per pick, as in `sdlc-capture`, at `step:plan`. Its Goal is the improvement, a Non-Goal is any change in what the product does, and Context links the comment. From there it is normal work: a plan, tests first, a check.
8. **Close it:** `scripts/sdlc close <N> "Picked: #<a>, #<b>. Turned down: <which, and why>"`.

## Output Baton

- `#N` closed with the owner's answer, and one Issue at `step:plan` + `ready` for each pick.

## Visual-First

Before and after as Mermaid in the comment, so the owner can see it on GitHub without opening a file.
