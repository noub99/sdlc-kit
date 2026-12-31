---
name: sdlc-kit
description: Sets up a project folder for the owner's 9-step SDLC workflow before any agent starts - checks and installs tools, adds the kit, creates the GitHub repo, labels, automatic checks, and branch rule, or sets the project up to work offline without GitHub. Can also create an Orca bot as the coordinator. Use when the owner asks to set up or start a project with the SDLC kit, when AGENTS.md says "Setup pending", or to update a project to a newer kit.
---

# sdlc-kit — Get a Project Ready

Everything here happens **before** the workflow starts. Do not plan or build anything in this session.

```mermaid
flowchart TD
    A["Check<br/>computer and folder"] --> B["Ask the owner once<br/>all questions together"]
    B --> C["Install what is missing"]
    C --> D["Set up the project<br/>files, GitHub, labels, first commit"]
    D --> E["Report, then stop<br/>owner opens a new session"]
```

`<skill>` is the folder this file is in. `<dir>` is the project folder: the one the owner named, otherwise the current one. The script does the work; do not do its steps by hand.

## Steps

1. **Check.** Changes nothing:
   ```bash
   bash <skill>/scripts/setup.sh check <dir>
   ```

2. **Ask once.** Put everything in one numbered message, each with your suggestion, so the owner can answer "yes to all". Ask only what applies:

   | Question | Suggest | Option |
   |---|---|---|
   | Work with GitHub, or offline? Offline, everything stays on this computer: no account needed, but also no copy elsewhere, no page to look at, and the kit cannot move it to GitHub later. | GitHub, unless they said offline or have no account | `--offline` |
   | Install the missing tools and skills? Name them. | Yes | step 3 |
   | Repo name, and private or public? | Folder name, private | `--repo`, `--public` |
   | Do agents use your GitHub account or their own? | Yours | `--agent-account` if their own |
   | Protect the default branch, so every change needs a PR and passing checks? | Yes | `--no-protect` if not |
   | Which companies' models will work here? The check lists the vendors of the installed tools; leave out those the owner has no plan for. With two or more, one writes the tests, another the code, and another checks. | Those found | `--vendors "anthropic, google"` |
   | The folder has files already. Put them in the first commit? List them, and point out secrets or junk. | Yes, if clean | `--include-existing` |
   | The project has code. Are these the right install, typecheck, lint, test, and build commands? Look them up first (`package.json`, `pyproject.toml`, `Makefile`). | What you found | `--install-cmd`, `--typecheck-cmd`, `--lint-cmd`, `--test-cmd`, `--build-cmd` |

   Offline, leave out the questions about the repo name and the GitHub account.

   Use `:` for a command the project will never need. With no code yet, do not ask about commands or a stack: the first plan decides them.

3. **Install**, if the owner agreed:
   ```bash
   bash <skill>/scripts/setup.sh install
   ```
   For an offline project, add `--offline` here and to `check`: it needs `jq` instead of `gh`, and no login. The installation itself still needs the internet.

   With GitHub: only the owner can log in. If the login or its access to Issues is missing, ask them to run `gh auth login --web` in a terminal, then check again. If `gh` then says it uses `GH_TOKEN` or `GITHUB_TOKEN`, that variable has to go first. A `note` about Issues means GitHub does not say: tell the owner, and go on. The four outside skills the check lists are part of the workflow, so suggest all that are missing. Node and Chrome matter only for projects with a UI. The rest of the setup can go on without any of these.

4. **Set up**, with the options from step 2:
   ```bash
   bash <skill>/scripts/setup.sh project <dir> --repo <name>
   ```
   Offline: `project <dir> --offline`, without `--repo`.

   If it stops, it says why. Fix that and run the same command again; finished parts are skipped. If files are in the way, show the owner the list and let them decide. Never overwrite them.

5. **Install the project's packages**, only if it already has code: run the confirmed install command in `<dir>` and report the result.

6. **Report** as a table: folder, repo link, labels, vendors, what the branch rule really enforces, outside skills, and commands set or decided later. Say plainly what is missing. With one vendor, say that agents from the same company will check each other. Offline, say that the whole folder, with its hidden `.git`, needs a backup. Unless GitHub enforces the owner's approval, "never merge without approval" is a rule agents follow, not a lock.

7. **Orca only:** if the owner uses Orca, offer them a bot that coordinates this project. If they agree, run this in a chat inside Orca:
   ```bash
   bash <skill>/scripts/setup.sh orca <dir>
   ```
   It adds the project to Orca and shows a card. The bot exists only once the owner presses **Create bot**. `--agent <id>` chooses the tool it runs on; without it, the one you run on.

8. **Stop.** This session started before the project's rules and agents existed, so the work starts in a new one. Give the owner this:

   | Tool | Start in `<dir>` |
   |---|---|
   | Claude Code | `claude --agent dev-coordinator` |
   | Antigravity | Choose `dev-coordinator` |
   | Grok | `GROK_AGENT=dev-coordinator grok`, and trust the folder when it asks. Until then it ignores the project's rules and skills |
   | Orca | Press **Create bot** on the card from step 7, then write to the bot |

   ```text
   I want to build: <what it is, in one or two sentences>
   Who uses it: <who>
   The most important thing it must do: <one thing>
   Not needed now: <what to leave out>
   ```

   If the script printed a setup PR, the owner merges that first.

## Updating a Project

When the owner asks to bring an existing project to this version of the kit:

1. On a new branch with nothing uncommitted, run `bash <skill>/scripts/setup.sh update <dir>`.
2. Compare the project's `AGENTS.md` with `<skill>/kit/AGENTS.md`. Bring over what changed in the kit. Keep the project's commands and its own additions, and leave out the "Setup pending" note. If the `Vendors:` line is new, ask the owner which companies' models work here and fill it in; `scripts/sdlc` stops without it.
   Projects from before the offline option also need "Offline Projects" and the `scripts/sdlc gh` line.
   If `.github/workflows/sdlc-checks.yml` is new, add what the project's commands need, such as its language version.
3. Open a PR that lists what changed. The owner merges it.
