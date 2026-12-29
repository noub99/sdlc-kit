# SDLC Kit

A skill that gets a new project ready for a 9-step software workflow, before any AI agent starts working in it. Works with Claude Code, Antigravity, Orca, and Grok.

It checks the computer, installs what is missing, adds the workflow files, creates the GitHub repo with its labels, and makes the first commit.

## The workflow

![The 9 steps. You say what you want to build. 1 Capture writes it as a GitHub Issue. 2 Grill: you answer questions. 3 Plan and UI. You merge the plan. 4 Handoff splits it into small Issues. For each one: 5 Build, 6 Check, you approve the merge, 7 Merge and Garden. Then 8 Finish tests the whole feature, and 9 Wrap up collects the lessons.](assets/workflow.svg)

All progress is saved in GitHub Issues and repo files, so any tool can pick up any step. [Full details](kit/docs/sdlc/README.md)

## On a new computer

Needs [Node 22+](https://nodejs.org) and the [GitHub CLI](https://cli.github.com).

```bash
gh auth login
npx skills add noub99/sdlc-kit -g -y -a claude-code -a antigravity -a grok
```

## For each new project

```bash
mkdir my-project && cd my-project
claude
```

Then type `/sdlc-kit`. In another tool, say "Set up this folder with the sdlc-kit skill." Answer its questions once.

Without an agent:

```bash
bash ~/.agents/skills/sdlc-kit/scripts/setup.sh project my-project
```

## How to start

When the setup is done, open a **new** session in the project folder:

| Tool | How to start |
|---|---|
| Claude Code | `claude --agent dev-coordinator` |
| Antigravity | Choose `dev-coordinator` |
| Grok | `GROK_AGENT=dev-coordinator grok`, and trust the folder when it asks. Until then it ignores the project's rules and skills |
| Orca | Paste `orca/dev-coordinator.md` into the coordinator agent |

Then say what you want to build:

```text
I want to build: <what it is, in one or two sentences>
Who uses it: <who>
The most important thing it must do: <one thing>
Not needed now: <what to leave out>
```

## Update

```bash
npx skills update sdlc-kit -g
```

New projects then use the new version. For an existing project, ask the agent there: "Update this project with the sdlc-kit skill."

## What is in here

| Path | What it is |
|---|---|
| `SKILL.md` | What the agent does when you run the skill |
| `scripts/setup.sh` | Does the actual work. Run it without arguments to see its options |
| `kit/` | Everything that goes into a project. [How the workflow works](kit/docs/sdlc/README.md) |
| `kit/skills/*.md` | The workflow steps. The script turns each into `skills/<name>/SKILL.md` |
| `kit/agents/` | The 6 roles for each tool. The text below the header is the same in all three |
| `assets/workflow.svg` | The workflow picture above. Update it when the steps change |

## Improving the kit

1. In a finished project, say "Collect the lessons." It writes `lessons.md`.
2. Open this repo in your agent and say: "Review `/path/to/project/lessons.md` and propose kit changes."
3. The agent proposes what to change and what to skip, and edits the kit only after you agree. Project names and details stay out, and `kit/lessons.md` stays empty.
4. Push, then update the skill on each computer.

## Credits

This kit builds on the work of two projects. Both use the MIT license.

| Project | How this kit uses it | Links |
|---|---|---|
| **Skills For Real Engineers** by Matt Pocock | The workflow builds on his skills. Agents use his `diagnosing-bugs` skill for hard bugs | [GitHub](https://github.com/mattpocock/skills) · [Website](https://aihero.dev/skills) · [`diagnosing-bugs`](https://github.com/mattpocock/skills/tree/main/skills/engineering/diagnosing-bugs) |
| **Taste Skill** by Leonxlnx | Agents use it for all UI design | [GitHub](https://github.com/Leonxlnx/taste-skill) · [Website](https://tasteskill.dev) · [`design-taste-frontend`](https://github.com/Leonxlnx/taste-skill/tree/main/skills/taste-skill) |

Neither is copied into this repo. The setup installs both from their own repos.

## License

[MIT](LICENSE)
