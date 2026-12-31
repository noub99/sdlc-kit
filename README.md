# SDLC Kit

**A small team of AI agents that builds software with you, step by step. You make the decisions. They do the work.**

You say what you want to build. One agent asks you questions, another makes a plan, another writes the code, and a different one checks it. Nothing reaches your main version until you approve it.

SDLC means "software development life cycle": the steps from an idea to finished software. This kit adds those steps to your project. It works with Claude Code, Antigravity, Orca, and Grok, and best with two or more of them: agents from different companies catch each other's mistakes.

## Why use it

An AI agent can write code quickly, but working with only one often goes wrong in the same ways:

| Problem | What this kit does |
|---|---|
| It guesses what you mean | It asks you questions first, then shows you a plan to approve |
| It says "done" when it is not | A different agent checks the work, from another company than the one that wrote it if you have two |
| New code breaks old code | Every new behavior gets a test before its code |
| It forgets everything when the chat ends | Plans, decisions, and progress are saved in your project and on GitHub |
| It repeats the same mistakes | Each fix also adds a check that catches that mistake next time. Lessons can become rules |

It is made for real projects that will grow. For a quick one-time script, it is more than you need.

## Meet the team

Each role is a set of instructions with one clear job. Your AI tool starts a separate agent for each job, so no agent checks its own work.

![The team. You talk to the Coordinator, who gives each job to one of five specialists: the Architect plans, the Designer draws the screens, the Builder writes tests and code, the Checker reviews and tests it and sends problems back to the Builder, and the Gardener merges checked work and saves the lessons.](assets/team.svg)

<details>
<summary>More about each role</summary>

| Role | What it does | Steps | What it must not do |
|---|---|---|---|
| **Coordinator** | The one you talk to. Writes down your request, asks you questions, gives each job to the right agent, and brings you the decisions | 1, 2, 4 | Write code |
| **Architect** | Plans how to build it, and splits the work into small parts | 3 | Write the product's code |
| **Designer** | Shows you three different looks to choose from, then draws each screen before it is built | 2, 3 | Write the product's code |
| **Builder** | Writes a test, then the code that passes it. With two AI companies, one Builder writes the tests and another the code. Also finds the cause of bugs | 5 | Merge its own work |
| **Checker** | Starts fresh, reviews the code, and runs the tests itself. Sends problems back to the Builder | 6, 8 | Fix the code, or trust what the Builder says about it |
| **Gardener** | Merges what passed the check, writes down the lessons, and suggests new rules | 7, 9 | Merge unchecked work, or change your main version or add a rule without your approval |

</details>

**And you, the owner.** You answer questions, approve the plan, then try the finished feature and approve it. You do not need to write code.

## How it works

![The 9 steps and who does each one. You say what you want to build. 1 Capture, by the Coordinator: writes it as a GitHub Issue. 2 Grill: you answer questions. 3 Plan and UI, by the Architect and Designer; risky plans get a second opinion. You merge the plan. 4 Handoff, by the Coordinator: splits it into small Issues. For each one: 5 Build, by the Builder: one vendor writes failing tests, another writes the code; 6 Check, by the Checker, from another vendor; 7 Merge and Garden, by the Gardener, who asks you first for small fixes and risky parts. Then 8 Finish: the Checker tests the whole feature, and you try it and approve it. 9 Wrap up, by the Gardener, collects the lessons.](assets/workflow.svg)

The small parts collect in a separate copy, so your main version stays as it was until you approve the whole feature. Small fixes skip the questions and the plan, and ask you before they go in. Risky work, such as logins, payments, or deleting data, also gets a security review, and asks you at every part.

A "vendor" is the company behind an AI model, such as Anthropic, Google, or xAI. With only one, the kit still works: a fresh agent does the checking.

All progress is saved on GitHub, so you can stop at any time and continue later, even with a different AI tool. [Read the full details](kit/docs/sdlc/README.md)

### Who does what in each step

Read across a row to see everything one agent does. Read down a column to see who works on that step.

![Who does what in each step. You: say what you want in step 1, answer questions in 2, approve the plan in 3, and try the feature and approve it in 8. Coordinator: writes it down in 1, asks you questions in 2, splits up the work in 4. Architect: makes the plan in 3. Designer: shows three looks in 2, draws the screens in 3. Builder: writes the tests first and then the code in 5. Checker: reviews and tests in 6, tests the whole feature in 8. Gardener: merges the work in 7, collects the lessons in 9. Steps 5 to 7 repeat for each small Issue.](assets/schedule.svg)

### An example

Say you want a booking page for a hair salon.

1. **You ask.** "I want to build a booking page for my hair salon."
2. **The Coordinator asks back.** "Can customers cancel online? Recommended: yes, up to 24 hours before." You can answer each question, or say "yes to all".
3. **The Designer shows three looks.** You pick one, and every later screen follows it.
4. **The Architect sends a plan.** You read it, and approve it or ask for changes.
5. **The Builder and the Checker work through the small parts,** such as "show free times" and "send a confirmation". You are asked only if a part is risky, or if they are stuck.
6. **The Checker tries the whole page** the way a customer would, and compares it with what you asked for.
7. **You try it yourself.** You get a few steps to follow and the known risks. Then you approve it, or say what to change.

### Words you will see

| Word | Meaning |
|---|---|
| **Agent** | An AI that does tasks on your computer, such as writing files and running commands |
| **Skill** | Written instructions that teach an agent how to do one kind of job |
| **Repo** | Your project's folder, with its full history, saved on GitHub |
| **Issue** | A page on GitHub that describes one piece of work |
| **Pull request (PR)** | A proposed change that waits for your approval |
| **Merge** | Accepting a proposed change into your project |
| **Test** | A small program that checks that the software does what it should |

## Before you start

You need a Mac or Linux computer (Windows is not tested), and:

- **One AI tool:** [Claude Code](https://code.claude.com/docs/en/quickstart), [Antigravity](https://antigravity.google), [Orca](https://github.com/stablyai/orca), or [Grok](https://docs.x.ai/build/overview). Each has its own account and prices, and Orca runs other AI tools, so it needs one of those too. Several agents use more of your plan than one chat does.
- **A [GitHub](https://github.com) account.** A free one is enough. You can also [work without GitHub](#without-github).
- **[Node 22 or newer](https://nodejs.org)** and the **[GitHub CLI](https://cli.github.com)**.
- **Google Chrome,** if your project has screens.
- **A second AI tool from another company,** if you can. It is optional, but it makes the checks much stronger.

## Get started

### 1. Install the kit, once per computer

Open a terminal and run:

```bash
gh auth login
npx skills add noub99/sdlc-kit -g -y -a claude-code -a antigravity -a grok
```

The first command logs you in to GitHub; skip it if you will work without GitHub. The second one installs the kit.

### 2. Set up your project, once per project

Make a new folder and open your AI tool in it. With Claude Code:

```bash
mkdir my-project && cd my-project
claude
```

Then type `/sdlc-kit`. In another tool, say "Set up this folder with the sdlc-kit skill."

It checks your computer and asks all its questions in one message. Then it installs what is missing, adds the workflow files, and creates your GitHub repo, private unless you choose public.

<details>
<summary>Set up without an AI agent</summary>

```bash
bash ~/.agents/skills/sdlc-kit/scripts/setup.sh project my-project
```

</details>

### 3. Start building

Close that session and open a **new** one in the same folder. This time you start with the Coordinator:

| Tool | How to start |
|---|---|
| Claude Code | `claude --agent dev-coordinator` |
| Antigravity | Choose `dev-coordinator` |
| Grok | `GROK_AGENT=dev-coordinator grok`, and trust the folder when it asks. Until then it ignores the project's rules and skills |
| Orca | Write to the project's coordinator bot, see [Orca bot](#orca-a-bot-as-your-coordinator) |

Then say what you want to build:

```text
I want to build: <what it is, in one or two sentences>
Who uses it: <who>
The most important thing it must do: <one thing>
Not needed now: <what to leave out>
```

### Without GitHub

You can keep everything on your computer. Say "Set up this folder with the sdlc-kit skill, offline", or run:

```bash
bash ~/.agents/skills/sdlc-kit/scripts/setup.sh project my-project --offline
```

The steps, the checks, and your approvals stay the same. What differs:

| | With GitHub | Offline |
|---|---|---|
| Account | GitHub login | None |
| Tools | `git`, `gh` | Git 2.38 or newer, `jq` |
| Issues and PRs | Pages on github.com | In the project's hidden `.git` folder. Ask your agent, or run `scripts/sdlc gh issue list` |
| You approve | In the chat or on GitHub | In the chat |
| Tests of every change | On GitHub's computers | On yours, on a clean copy |
| Backup | GitHub has a copy | **Yours to make:** the whole folder, with `.git` |
| Several computers or people | Yes | No |

The AI tools themselves still need the internet, unless they run a local model. The kit cannot move an offline project to GitHub later, or the other way round.

### Orca: a bot as your coordinator

In a chat inside Orca, say "Create the Orca bot for this project with the sdlc-kit skill", and press **Create bot** on the card. From then on you write only to that bot. It starts a separate Orca worker for each job, from the company that may do it, and is woken when one finishes. Decisions wait for you under **Needs you**. If you like, it also looks for forgotten work every hour.

### Useful things to say later

| When | Say |
|---|---|
| You want to know where things stand | "What is next?" |
| You want to continue a piece of work, in any tool | "Pick up Issue #N." |
| An agent should always do something your way | "Make that a rule." |
| Your idea is huge or still vague | "This is a big idea. Help me find where to start." |
| The code has grown, and you want to know if it is still in good shape | "Check the health of the code." |
| The project is finished | "Collect the lessons." |

### When only you can do it

Some things need you, such as opening a Stripe account or creating an API key. The agent then writes a small script for you. It opens each page, tells you what to click, and saves what you paste on your own computer, or as a GitHub secret. **Never paste a password or key into the chat.** The agents are told not to ask for one.

## Good to know

- **AI agents can still make mistakes.** The checks catch many problems, not all. Read the risks before you approve.
- **Every move goes through one command, `scripts/sdlc`.** It refuses to merge without a passed check, passing automatic checks, and your approval where it is needed. It stops mistakes and shortcuts. It cannot stop an agent that ignores it, or one that lies about who it is.
- **Approval is a rule for the agents, and not always a lock.** GitHub can only enforce it if your agents use their own GitHub account and your plan allows branch protection. The setup tells you what applies to your project.
- **The tests also run on GitHub,** on a clean computer, for every proposed change. Private repos on a free plan have a monthly limit of minutes for this.

### Optional: see your agents live

If you run a war room, a page that shows what every agent is doing, set its address before you start your agents:

```bash
export SDLC_LIVE_URL=http://127.0.0.1:4320
```

`scripts/sdlc` then reports every move to it. An agent that has the war room's MCP tools can use those instead. Without a war room, nothing changes.

## Update

```bash
npx skills update sdlc-kit -g
```

New projects then use the new version. For an existing project, ask the agent there: "Update this project with the sdlc-kit skill."

## What is in this repo

| Path | What it is |
|---|---|
| `SKILL.md` | What the agent does when you run the skill |
| `scripts/setup.sh` | Does the actual work. Run it without arguments to see its options |
| `kit/` | Everything that goes into a project |
| `kit/skills/*.md` | The workflow steps. The script turns each into `skills/<name>/SKILL.md` |
| `kit/scripts/sdlc-local` | Stands in for GitHub when a project works offline |
| `tests/offline.sh` | Runs the whole workflow offline in throwaway folders. Run it after changing a script |
| `kit/scripts/sdlc` | The command agents use for every move: labels, gates, merges, war room |
| `kit/workflows/` | The automatic checks on GitHub |
| `kit/agents/` | The 6 roles for each tool. The rules below the header are the same in all three; Orca's coordinator also has the part about running as a bot |
| `assets/` | The three pictures above. Update them when the steps or roles change |

## Improving the kit

1. In a finished project, say "Collect the lessons." It writes `lessons.md`.
2. Open this repo in your agent and say: "Review `/path/to/project/lessons.md` and propose kit changes."
3. The agent proposes what to change and what to skip, and edits the kit only after you agree. Project names and details stay out, and `kit/lessons.md` stays empty.
4. Push, then update the skill on each computer.

## Credits

This kit builds on the work of two projects. Both use the MIT license.

| Project | How this kit uses it | Links |
|---|---|---|
| **Skills For Real Engineers** by Matt Pocock | The workflow builds on his skills. See below for each one | [GitHub](https://github.com/mattpocock/skills) · [Website](https://aihero.dev/skills) |
| **Taste Skill** by Leonxlnx | Agents use it for all UI design | [GitHub](https://github.com/Leonxlnx/taste-skill) · [Website](https://tasteskill.dev) · [`design-taste-frontend`](https://github.com/Leonxlnx/taste-skill/tree/main/skills/taste-skill) |

**Matt Pocock's skills in this kit**

| Skill | Used for | How |
|---|---|---|
| [`diagnosing-bugs`](https://github.com/mattpocock/skills/tree/main/skills/engineering/diagnosing-bugs) | Finding the cause of hard bugs | Installed |
| [`codebase-design`](https://github.com/mattpocock/skills/tree/main/skills/engineering/codebase-design) | Designing code that is easy to change and test | Installed |
| [`wizard`](https://github.com/mattpocock/skills/tree/main/skills/engineering/wizard) | The script that guides you through accounts and keys | Installed |
| [`improve-codebase-architecture`](https://github.com/mattpocock/skills/tree/main/skills/engineering/improve-codebase-architecture) | The code health check, offered after every few features | Idea |
| [`wayfinder`](https://github.com/mattpocock/skills/tree/main/skills/engineering/wayfinder) | The map of decisions for a very big idea | Idea |
| [`research`](https://github.com/mattpocock/skills/tree/main/skills/engineering/research) | Checking outside facts at the official source before planning | Idea |
| [`retro`](https://github.com/mattpocock/skills/tree/main/skills/engineering/retro) | Looking back at what slowed the work down | Idea |

**Installed** means the setup installs the skill from its own repo, and agents use it as it is, except where the workflow has its own rule. **Idea** means the kit has its own version, written to fit the 9 steps. No files from either project are copied into this repo.

## License

[MIT](LICENSE)
