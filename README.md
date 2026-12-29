# SDLC Kit

A skill that gets a new project ready for a 9-step software workflow, before any AI agent starts working in it. Works with Claude Code, Antigravity, Orca, and Grok.

It checks the computer, installs what is missing, adds the workflow files, creates the GitHub repo with its labels, and makes the first commit.

## On a new computer

Needs [Node 22+](https://nodejs.org) and the [GitHub CLI](https://cli.github.com).

```bash
gh auth login
gh auth setup-git      # lets npx download this private repo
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

## Improving the kit

1. In a finished project, say "Collect the lessons." It writes `lessons.md`.
2. Open this repo in your agent and say: "Review `/path/to/project/lessons.md` and propose kit changes."
3. The agent proposes what to change and what to skip, and edits the kit only after you agree. Project names and details stay out, and `kit/lessons.md` stays empty.
4. Push, then update the skill on each computer.
