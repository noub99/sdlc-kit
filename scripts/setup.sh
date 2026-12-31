#!/usr/bin/env bash
# Gets a computer and a project folder ready for the SDLC kit. Safe to run again.
#
#   setup.sh check   [DIR] [--offline] show what is ready and what is missing; changes nothing
#   setup.sh install [--offline]       install what is missing: git, gh (offline: jq), outside skills
#   setup.sh project DIR [options]     add the kit, connect GitHub, commit, push
#   setup.sh update  DIR               bring a project's kit files to this version
#   setup.sh orca    DIR [--agent ID]  add the project to Orca and propose a coordinator bot for it
#
# Options for "project":
#   --repo NAME          GitHub repo to create, NAME or OWNER/NAME (default: the folder's name)
#   --public             make the new repo public (default: private)
#   --offline            work without GitHub: Issues, PRs, and checks stay on this computer
#   --no-github          only add the files; run again later to connect GitHub
#   --vendors LIST       companies whose models work here, such as "anthropic, google"
#                        (default: the ones whose tools are installed)
#   --include-existing   also commit files that were already in the folder
#   --agent-account      agents use their own GitHub account, so GitHub can require your approval
#   --no-protect         do not protect the default branch
#   --install-cmd CMD, --typecheck-cmd CMD, --lint-cmd CMD, --test-cmd CMD, --build-cmd CMD
#                        repo commands for a project that already has code

set -euo pipefail

root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)
kit="$root/kit"
# Skills the workflow uses from outside the kit: name|shown as|source|used for. Keep in step with kit/AGENTS.md.
outside="design-taste-frontend|Taste Skill|Leonxlnx/taste-skill#v2.6.0|UI design
diagnosing-bugs|diagnosing-bugs|mattpocock/skills#v1.3.2|bugs whose cause is not obvious
codebase-design|codebase-design|mattpocock/skills#v1.3.2|the design of modules
wizard|wizard|mattpocock/skills#v1.3.2|accounts and keys only you can get"
pending='> **Setup pending.**'

die()  { printf 'STOPPED: %s\n' "$*" >&2; exit 1; }
say()  { printf '%s\n' "$*"; }
row()  { printf '%-9s %-22s %s\n' "$1" "$2" "${3:-}"; }
have() { command -v "$1" >/dev/null 2>&1; }
usage() { sed -n '2,22s/^# \{0,1\}//p' "${BASH_SOURCE[0]}"; }

# --- What is on this computer ---

gh_login()  { have gh && gh api user --jq .login 2>/dev/null; }
origin_slug() { git -C "$1" remote get-url origin 2>/dev/null | sed -E 's#^(https://[^/]+/|ssh://[^/]+/|[^:/]+:)##; s#\.git$##'; }

# Can this login work with Issues? Prints yes, no, off (turned off in the repo), or unsure. Only reads.
# A normal login lists its rights. A fine-grained token does not, and GitHub hides a missing right on public
# repos, so look at a private one. Being able to read does not prove being able to write: that stays unsure.
issues_access() { # [OWNER/NAME]
  local on scopes r
  if [ -n "${1:-}" ]; then
    on=$(gh api "repos/$1" --jq .has_issues 2>/dev/null) || { say unsure; return; }
    [ "$on" != false ] || { say off; return; }
  fi
  scopes=$(gh api -i user 2>/dev/null | tr -d '\r' | sed -n 's/^[Xx]-[Oo][Aa]uth-[Ss]copes: *//p') || true
  case ", $scopes," in
    *", repo,"*) say yes; return ;;
    *", public_repo,"*) say unsure; return ;;
    ", ,") ;;
    *) say no; return ;;
  esac
  for r in "${1:-}" "$(gh api 'user/repos?visibility=private&sort=pushed&per_page=1' --jq '.[0].full_name // ""' 2>/dev/null || true)"; do
    [ -n "$r" ] || continue
    case $(gh api "repos/$r/issues?per_page=1" 2>&1 || true) in *"Resource not accessible"*) say no; return ;; esac
  done
  say unsure
}
need_issues() { # [OWNER/NAME]
  case $(issues_access "${1:-}") in
    no)  die "this GitHub login may not use Issues, and the whole workflow runs on them. Run: gh auth login --web. Then run this again." ;;
    off) die "Issues are turned off in $1. Run: gh repo edit $1 --enable-issues. Then run this again." ;;
  esac
}
node_major() { node -p 'process.versions.node.split(".")[0]' 2>/dev/null || echo 0; }
has_skill() { [ -f "$HOME/.agents/skills/$1/SKILL.md" ] || [ -f "$HOME/.claude/skills/$1/SKILL.md" ]; }
show_skills() {
  local name label source use
  while IFS='|' read -r name label source use; do
    if has_skill "$name"; then row ready "$label" "for $use"; else row MISSING "$label" "for $use: setup.sh install"; fi
  done <<<"$outside"
}
has_chrome() {
  [ -d "/Applications/Google Chrome.app" ] || [ -d "$HOME/Applications/Google Chrome.app" ] ||
    have google-chrome || have google-chrome-stable || have chromium || have chromium-browser
}

# The companies behind the installed agent tools. Orca is left out: it runs the others.
found_vendors() {
  local pair list=""
  for pair in claude:anthropic agy:google grok:xai; do
    if have "${pair%%:*}"; then list="$list${list:+, }${pair#*:}"; fi
  done
  printf '%s' "$list"
}

# Offline merges need "git merge-tree --write-tree"
new_git() { have git && [ "$(printf '2.38\n%s\n' "$(git version | awk '{print $3}')" | sort -t. -k1,1n -k2,2n | head -1)" = 2.38 ]; }
is_offline() { [ -f "$1/.git/sdlc.git/sdlc/repo.json" ]; }

cmd_check() {
  local missing=0 login c found="" slug="" offline=0 dir=""
  while [ $# -gt 0 ]; do case $1 in --offline) offline=1 ;; -*) die "unknown option: $1" ;; *) dir=$1 ;; esac; shift; done
  set -- ${dir:+"$dir"}
  if [ -n "$dir" ] && is_offline "$dir"; then offline=1; fi
  if have git; then row ready git; else row MISSING git "setup.sh install"; missing=1; fi
  if [ "$offline" = 1 ]; then
    if have git && ! new_git; then row MISSING "Git 2.38+" "offline merges need it; this is $(git version)"; missing=1; fi
    if have jq; then row ready jq; else row MISSING jq "setup.sh install --offline"; missing=1; fi
    row "not used" GitHub "this project works offline"
  elif have gh; then row ready gh; else row MISSING gh "setup.sh install"; missing=1; fi
  if [ "$offline" = 1 ]; then :
  elif login=$(gh_login); then
    row ready "GitHub login" "$login"
    if [ -n "${1:-}" ]; then slug=$(origin_slug "$1" || true); fi
    case $(issues_access "$slug") in
      yes) row ready "GitHub Issues" ;;
      no)  row MISSING "GitHub Issues" "this login may not use them. Only you can do this: gh auth login --web"; missing=1 ;;
      off) row MISSING "GitHub Issues" "turned off in $slug: gh repo edit $slug --enable-issues"; missing=1 ;;
      *)   row note "GitHub Issues" "cannot tell if this login may use them. If not: gh auth login --web" ;;
    esac
  else row MISSING "GitHub login" "only you can do this: gh auth login"; missing=1; fi

  say ""; say "Skills the workflow uses:"; show_skills
  say ""; say "Only for projects with a UI:"
  if [ "$(node_major)" -ge 22 ]; then row ready "Node 22+"; else row MISSING "Node 22+" "https://nodejs.org"; fi
  if has_chrome; then row ready Chrome; else row MISSING Chrome "https://www.google.com/chrome"; fi

  for c in claude agy grok orca; do if have "$c"; then found="$found $c"; fi; done
  say ""; say "Agents found:${found:- none}"; say "Their vendors: $(found_vendors)"

  if [ -n "${1:-}" ]; then say ""; check_folder "$1"; fi
  return "$missing"
}

check_folder() {
  local dir=$1 others clash
  say "Folder: $dir"
  if [ ! -d "$dir" ]; then row new "" "will be created"; return; fi
  dir=$(cd "$dir" && pwd -P)
  if [ -f "$dir/skills/sdlc-capture/SKILL.md" ]; then
    if grep -qF "$pending" "$dir/AGENTS.md" 2>/dev/null; then row PENDING kit "added, but GitHub is not connected"
    else row ready kit "already set up$(! is_offline "$dir" || say ", works offline")"; fi
    return
  fi
  others=$(find "$dir" -mindepth 1 -maxdepth 1 ! -name .git ! -name .DS_Store | wc -l | tr -d ' ')
  if [ "$others" = 0 ]; then row ready files "empty"; else row note files "$others files or folders already here"; fi
  if git -C "$dir" remote get-url origin >/dev/null 2>&1; then row ready GitHub "$(git -C "$dir" remote get-url origin)"
  else row new GitHub "a repo will be created, unless you choose to work offline"; fi
  clash=$(conflicts "$dir")
  if [ -n "$clash" ]; then row STOP conflicts "these exist and would be replaced:"; say "$clash"; fi
}

cmd_install() {
  local pkgs="" c sudo="" name label source use tools="git gh"
  case ${1:-} in '') ;; --offline) tools="git jq" ;; *) die "unknown option: $1" ;; esac
  for c in $tools; do have "$c" || pkgs="$pkgs $c"; done
  if [ -n "$pkgs" ]; then
    if have brew; then
      # shellcheck disable=SC2086
      brew install $pkgs
    elif have apt-get && { [ "$(id -u)" = 0 ] || sudo -n true 2>/dev/null; }; then
      [ "$(id -u)" = 0 ] || sudo=sudo
      # shellcheck disable=SC2086
      $sudo apt-get update && $sudo apt-get install -y $pkgs
    else
      say "Cannot install$pkgs automatically here. See https://git-scm.com/downloads, https://cli.github.com, and https://jqlang.org/download"
    fi
  fi
  while IFS='|' read -r name label source use; do
    if has_skill "$name"; then continue; fi
    if ! have npx; then say "$label needs Node 22+ first: https://nodejs.org"; continue; fi
    npx -y skills add "$source" --skill "$name" -g -y -a claude-code -a antigravity -a grok </dev/null ||
      say "Could not install $label."
  done <<<"$outside"
  say ""
  cmd_check "$@"
}

# --- The kit's files ---

# One "file in the kit <TAB> file in the project" per line. Skills are stored flat, so that tools
# do not list the workflow skills in every project on this computer.
kit_files() {
  (cd "$kit" && find . -type f ! -name .DS_Store | sed 's|^\./||' | LC_ALL=C sort) | while IFS= read -r f; do
    case $f in
      skills/*.md)          printf '%s\tskills/%s/SKILL.md\n' "$f" "$(basename "$f" .md)" ;;
      agents/claude/*)      printf '%s\t.claude/agents/%s\n' "$f" "${f##*/}" ;;
      agents/antigravity/*) printf '%s\t.agents/agents/%s\n' "$f" "${f##*/}" ;;
      workflows/*)          printf '%s\t.github/workflows/%s\n' "$f" "${f##*/}" ;;
      agents/orca/*)        printf '%s\torca/%s\n' "$f" "${f##*/}" ;;
      *)                    printf '%s\t%s\n' "$f" "$f" ;;
    esac
  done
}

conflicts() {
  local src dest
  kit_files | while IFS=$'\t' read -r src dest; do
    if [ -e "$1/$dest" ] && ! cmp -s "$kit/$src" "$1/$dest"; then say "  $dest"; fi
  done
  if [ -e "$1/CLAUDE.md" ] && [ "$(cat "$1/CLAUDE.md")" != "@AGENTS.md" ]; then say "  CLAUDE.md"; fi
}

copy_files() { # DIR new|update
  local src dest s n d
  kit_files | while IFS=$'\t' read -r src dest; do
    if [ "$2" = new ] && [ -e "$1/$dest" ]; then continue; fi
    if [ "$2" = update ]; then case $dest in AGENTS.md|lessons.md) continue ;; .github/*) [ ! -e "$1/$dest" ] || continue ;; esac; fi
    mkdir -p "$1/$(dirname "$dest")"
    cp "$kit/$src" "$1/$dest"
  done
  chmod +x "$1/scripts/emit-sdlc-event.sh" "$1/scripts/sdlc" "$1/scripts/sdlc-local"
  [ -e "$1/CLAUDE.md" ] || say "@AGENTS.md" >"$1/CLAUDE.md"
  for s in "$kit"/skills/*.md; do
    n=$(basename "$s" .md)
    for d in .claude .agents; do mkdir -p "$1/$d/skills"; ln -sfn "../../skills/$n" "$1/$d/skills/$n"; done
  done
}

ignore_files() {
  local f="$1/.gitignore" l
  if [ -s "$f" ] && [ -n "$(tail -c1 "$f")" ]; then say "" >>"$f"; fi
  for l in .DS_Store .env .env.local .taste-skill/; do
    grep -qxF -- "$l" "$f" 2>/dev/null || say "$l" >>"$f"
  done
}

# Every path the kit owns in a project, for "git add"
kit_paths() {
  local n
  kit_files | cut -f2
  say CLAUDE.md; say .gitignore
  for n in "$kit"/skills/*.md; do n=$(basename "$n" .md); say ".claude/skills/$n"; say ".agents/skills/$n"; done
}

rewrite_agents_md() { # DIR AWK_PROGRAM
  local tmp; tmp=$(mktemp)
  awk "$2" "$1/AGENTS.md" >"$tmp"; cat "$tmp" >"$1/AGENTS.md"; rm -f "$tmp"
}

set_command() { # DIR PLACEHOLDER VALUE
  KEY="[$2]" VALUE="$3" rewrite_agents_md "$1" '
    { i = index($0, ENVIRON["KEY"])
      if (i) $0 = substr($0, 1, i - 1) ENVIRON["VALUE"] substr($0, i + length(ENVIRON["KEY"])); print }'
}

# --- GitHub ---

make_labels() { # OWNER/NAME
  local name color text
  while IFS='|' read -r name color text; do
    gh label create "$name" --repo "$1" --color "$color" --description "$text" --force >/dev/null ||
      die "could not create the label $name on $1. Run the same command again."
  done <<'LABELS'
step:capture|C5DEF5|Step 1: capture request as Issue
step:grill|1D76DB|Step 2: settle open decisions
step:plan|5319E7|Step 3: architecture and UI plan
step:handoff|FBCA04|Step 4: slice and write specs
step:build|0052CC|Step 5: implement one slice
step:check|D93F0B|Step 6: independent check
step:merge|006B75|Step 7: merge after owner approval
step:garden|C2E0C6|Step 7: record lessons before closing
step:finish|0B7285|Step 8: check the whole feature against its goal
ready|0E8A16|Available to claim
in-progress|FFD700|Claimed by one agent
blocked|B60205|Waiting on Depends on #M
needs-owner|E99695|Waiting for the owner; step label says why
size:small|EDEDED|One obvious PR, no plan needed
size:normal|BFBFBF|Full workflow
size:high-risk|7A0019|Full workflow + security review
LABELS
}

protect() { # OWNER/NAME BRANCH REVIEWS new|existing
  local out checks=null url="repos/$1/branches/$2/protection"
  # In a repo with its own history, the checks may need work before they can pass
  if [ "$4" = new ]; then checks='{"strict": false, "contexts": ["sdlc-checks"]}'; fi
  if gh api "$url" >/dev/null 2>&1; then say "already protected; left as it was"; return; fi
  if out=$(gh api -X PUT "$url" --input - 2>&1 <<JSON
{"required_status_checks": $checks, "enforce_admins": true, "restrictions": null,
 "required_pull_request_reviews": {"required_approving_review_count": $3}}
JSON
  ); then
    if [ "$3" = 0 ]; then say "every change needs a PR, but an agent could still merge one"
    else say "no merge without your approval"; fi
  else
    case $out in
      *403*) say "NOT protected: GitHub needs a paid plan for this on private repos" ;;
      *)     say "NOT protected: $(printf '%s' "$out" | head -1)" ;;
    esac
  fi
}

# --- Offline: a store on this computer instead of GitHub ---

make_store() { # BRANCH PROTECT; run inside the project. Safe to run again after a stop halfway.
  local store; store="$(git rev-parse --absolute-git-dir)/sdlc.git"
  if [ ! -d "$store" ]; then git init -q --bare -b "$1" "$store"; fi
  mkdir -p "$store/sdlc/items" "$store/sdlc/checks"
  # Merges are made in the store, so it needs the same name as the project
  git -C "$store" config user.name "$(git config user.name)"
  git -C "$store" config user.email "$(git config user.email)"
  if git remote get-url origin >/dev/null 2>&1; then git config remote.origin.url "$store"; else git remote add origin "$store"; fi
  git push -q -u origin "HEAD:refs/heads/$1" || die "could not push to $store"
  if [ "$2" = 1 ]; then
    cat >"$store/hooks/update" <<HOOK
#!/bin/sh
# Every change to $1 needs a PR. scripts/sdlc merge does not come through here.
if [ "\$1" = "refs/heads/$1" ]; then echo "$1 changes only through a PR: scripts/sdlc merge" >&2; exit 1; fi
HOOK
    chmod +x "$store/hooks/update"
  fi
  # Last, because this file is what makes the project an offline one
  printf '{"name": "local/%s", "main": "%s"}\n' "$(basename "$PWD" | tr -c 'A-Za-z0-9._\n-' '-')" "$1" >"$store/sdlc/repo.json"
}

# --- Set up a project ---

commit_kit() { # INCLUDE_EXISTING: removes the setup note and commits, inside the project
  rewrite_agents_md . 'index($0, "> **Setup pending.**") == 1 { skip = 1; next } skip && $0 == "" { skip = 0; next } { skip = 0; print }'
  if [ "$1" = 1 ]; then git add -A; git commit -q -m "Add SDLC kit"
  else
    kit_paths | git add --pathspec-from-file=-
    kit_paths | git commit -q -m "Add SDLC kit" --only --pathspec-from-file=-
  fi
}

finish_offline() { # INCLUDE_EXISTING PROTECT; inside the project
  local branch left
  if [ -z "$(git config user.name || true)" ]; then git config --local user.name "$(id -un)"; fi
  if [ -z "$(git config user.email || true)" ]; then git config --local user.email "$(id -un)@localhost"; fi
  branch=$(git symbolic-ref --short HEAD) || die "this folder is not on a branch. Switch to your main branch first."
  if ! is_offline .; then
    if grep -qF "$pending" AGENTS.md || ! git cat-file -e HEAD:AGENTS.md 2>/dev/null; then commit_kit "$1"; fi
    make_store "$branch" "$2"
  fi
  row done folder "$PWD"
  row "not used" GitHub "Issues, PRs, and checks stay in .git/sdlc.git"
  row done "main branch" "$(jq -r .main .git/sdlc.git/sdlc/repo.json)$([ ! -x .git/sdlc.git/hooks/update ] || say ", changes only through a PR")"
  if grep -q '^Vendors: \[' AGENTS.md; then row MISSING vendors "fill in the Vendors line in AGENTS.md"; else row done vendors "$(sed -n 's/^Vendors: //p' AGENTS.md)"; fi
  show_skills
  if grep -q '^\[[A-Z]*_CMD\]$' AGENTS.md; then row later "repo commands" "decided in the first plan"; else row done "repo commands"; fi
  left=$(git status --short)
  if [ -n "$left" ]; then say ""; say "Not committed:"; say "$left"; fi
  say ""
  say "BACK UP the whole folder, with its hidden .git folder: there is no other copy."
  say "NEXT: open a new agent session in this folder and say what you want to build."
}

cmd_project() {
  [ $# -ge 1 ] || die "which folder? setup.sh project DIR"
  local dir=$1 top=""; shift
  local repo="" vendors="" vis=private github=1 offline=0 existing=0 reviews=0 protect=1 cmds=() opt
  while [ $# -gt 0 ]; do
    opt=$1; shift
    case $opt in
      --public) vis=public ;;
      --no-github) github=0 ;;
      --offline) offline=1 ;;
      --include-existing) existing=1 ;;
      --agent-account) reviews=1 ;;
      --no-protect) protect=0 ;;
      --repo|--vendors|--install-cmd|--typecheck-cmd|--lint-cmd|--test-cmd|--build-cmd)
        [ $# -gt 0 ] || die "$opt needs a value"
        if [ "$opt" = --repo ]; then repo=$1
        elif [ "$opt" = --vendors ]; then vendors=$1
        else cmds+=("$(printf '%s' "${opt#--}" | tr 'a-z-' 'A-Z_')" "$1"); fi
        shift ;;
      *) die "unknown option: $opt" ;;
    esac
  done

  # Check everything that can stop us before changing anything
  have git || die "git is missing. Run: setup.sh install"
  local login=""
  if [ -d "$dir" ] && is_offline "$dir"; then
    [ "$offline" = 1 ] || die "this project works offline. Finish or repeat its setup with --offline. The kit cannot move it to GitHub yet."
  fi
  if [ "$offline" = 1 ]; then
    [ -z "$repo" ] && [ "$vis" = private ] && [ "$reviews" = 0 ] || die "--repo, --public, and --agent-account are for GitHub. Leave them out with --offline."
    github=0
    have jq || die "jq is missing. Run: setup.sh install --offline"
    new_git || die "offline merges need Git 2.38 or newer; this is $(git version)"
    top=$(git -C "$dir" config --get remote.origin.url 2>/dev/null || true)
    case $top in ''|*/.git/sdlc.git) ;; *) die "this folder is already connected to $top. An offline project needs a folder without an origin." ;; esac
  fi
  if [ "$github" = 1 ]; then
    have gh || die "gh is missing. Run: setup.sh install"
    login=$(gh_login) || die "not logged in to GitHub, or GitHub is unreachable. Run: gh auth login"
    need_issues "$(origin_slug "$dir" || true)"
  fi
  local clash
  if [ -d "$dir" ]; then
    dir=$(cd "$dir" && pwd -P)
    case $dir in /|"$(cd "$HOME" && pwd -P)"|"$root"|"$root"/*) die "$dir is not a project folder" ;; esac
    top=$(git -C "$dir" rev-parse --show-toplevel 2>/dev/null || true)
    [ -z "$top" ] || [ "$top" = "$dir" ] || die "this folder is inside another git repo: $top"
    if [ ! -f "$dir/skills/sdlc-capture/SKILL.md" ]; then
      clash=$(conflicts "$dir")
      [ -z "$clash" ] || die "these files already exist and are different. Nothing was changed:"$'\n'"$clash"
    fi
  else
    top=$(git -C "$(dirname "$dir")" rev-parse --show-toplevel 2>/dev/null || true)
    [ -z "$top" ] || die "this folder would be inside another git repo: $top"
    mkdir -p "$dir"; dir=$(cd "$dir" && pwd -P)
  fi

  local slug="" branch="" remote_heads=""
  if [ "$github" = 1 ]; then
    if git -C "$dir" remote get-url origin >/dev/null 2>&1; then slug=$(origin_slug "$dir")
    else
      repo=${repo:-$(basename "$dir" | tr ' ' '-')}
      case $repo in */*) ;; *) repo="$login/$repo" ;; esac
      ! gh repo view "$repo" >/dev/null 2>&1 ||
        die "$repo already exists on GitHub. Choose another name with --repo, or clone it and run this in the clone."
    fi
  fi

  # Files
  copy_files "$dir" new
  ignore_files "$dir"
  vendors=${vendors:-$(found_vendors)}
  if [ -n "$vendors" ]; then set_command "$dir" VENDORS "$vendors"; fi
  local i=0
  while [ "$i" -lt "${#cmds[@]}" ]; do set_command "$dir" "${cmds[$i]}" "${cmds[$((i + 1))]}"; i=$((i + 2)); done
  cd "$dir"
  [ -n "$top" ] || git init -q -b main

  if [ "$github" = 0 ] && [ "$offline" = 0 ]; then
    row done files "$dir"
    row later GitHub "run this again without --no-github"
    say ""; say "Setup is not finished: nothing is committed, and agents will ask for GitHub first."
    return
  fi

  if [ "$offline" = 1 ]; then finish_offline "$existing" "$protect"; return; fi

  # A new computer often has no git name and no git login for GitHub. Set both for this repo only.
  if [ -z "$(git config user.name || true)" ]; then git config --local user.name "$login"; fi
  if [ -z "$(git config user.email || true)" ]; then
    git config --local user.email "$(gh api user --jq '"\(.id)+\(.login)@users.noreply.github.com"')"
  fi
  if [ -z "$(git config --get-all credential.https://github.com.helper || true)" ]; then
    git config --local --add credential.https://github.com.helper ""
    git config --local --add credential.https://github.com.helper '!gh auth git-credential'
  fi

  if [ -z "$slug" ]; then
    gh repo create "$repo" "--$vis" --source . --remote origin >/dev/null || die "could not create $repo"
    slug=$repo
    need_issues "$slug"
  fi
  remote_heads=$(GIT_TERMINAL_PROMPT=0 git ls-remote --heads origin) || die "cannot reach origin. Check it, then run this again."
  make_labels "$slug"

  # A repo that already has commits on GitHub gets a PR. A new one gets the only commit allowed without a PR.
  local base pr="" commit=0
  if grep -qF "$pending" AGENTS.md || ! git cat-file -e HEAD:AGENTS.md 2>/dev/null; then commit=1; fi
  base=$(git symbolic-ref --short HEAD)
  if [ -n "$remote_heads" ]; then
    base=$(gh repo view "$slug" --json defaultBranchRef --jq .defaultBranchRef.name)
    if [ "$commit" = 1 ]; then
      git rev-parse -q --verify HEAD >/dev/null || die "$slug already has commits. Clone it and run this in the clone."
      git switch -q sdlc/init 2>/dev/null || git switch -q -c sdlc/init
    fi
  fi
  branch=$(git symbolic-ref --short HEAD)

  if [ "$commit" = 1 ]; then
    commit_kit "$existing"
  fi
  if [ "$branch" = sdlc/init ] || [ -z "$remote_heads" ]; then
    git push -q -u origin HEAD || die "GitHub refused the push. If it names the \"workflow\" scope, run: gh auth refresh -s workflow. Then run this again."
  fi
  if [ "$branch" = sdlc/init ]; then
    pr=$(gh pr list --repo "$slug" --head sdlc/init --state open --json url --jq '.[0].url // ""')
    [ -n "$pr" ] || pr=$(gh pr create --repo "$slug" --base "$base" --head sdlc/init --title "Add SDLC kit" \
      --body "Adds the SDLC workflow: \`AGENTS.md\`, step skills, agent roles, and templates. Start with \`docs/sdlc/README.md\`." | tail -1)
  fi

  local rule="not requested" left
  if [ "$protect" = 1 ]; then rule=$(protect "$slug" "$base" "$reviews" "$([ -z "$remote_heads" ] && say new || say existing)"); fi
  scripts/emit-sdlc-event.sh "$slug" init setup done sdlc-kit "kit installed" || true

  row done folder "$dir"
  row done GitHub "https://github.com/$slug"
  row done labels "16"
  row done "branch rule" "$rule"
  if grep -q '^Vendors: \[' AGENTS.md; then row MISSING vendors "fill in the Vendors line in AGENTS.md"; else row done vendors "$(sed -n 's/^Vendors: //p' AGENTS.md)"; fi
  show_skills
  if grep -q '^\[[A-Z]*_CMD\]$' AGENTS.md; then row later "repo commands" "decided in the first plan"; else row done "repo commands"; fi
  left=$(git status --short)
  if [ -n "$left" ]; then say ""; say "Not committed:"; say "$left"; fi
  say ""
  if [ -n "$pr" ]; then say "NEXT: merge the setup PR: $pr"; else say "NEXT: open a new agent session in this folder and say what you want to build."; fi
}

# --- Bring a project to this version of the kit ---

cmd_update() {
  [ $# -eq 1 ] || die "which project? setup.sh update DIR"
  local dir; dir=$(cd "$1" && pwd -P)
  [ -f "$dir/skills/sdlc-capture/SKILL.md" ] || die "$dir does not have the kit. Use: setup.sh project"
  [ -z "$(git -C "$dir" status --porcelain)" ] || die "commit your changes in $dir first"
  copy_files "$dir" update
  git -C "$dir" status --short
  say ""
  say "Not touched: AGENTS.md, CLAUDE.md, lessons.md, docs/sdlc/rules/. Compare AGENTS.md with $kit/AGENTS.md."
}

# --- Orca: a bot as the coordinator ---

cmd_orca() {
  [ $# -ge 1 ] || die "which project? setup.sh orca DIR"
  local dir agent="" name orca=${ORCA_CLI_COMMAND:-orca}
  dir=$(cd "$1" && pwd -P); shift
  while [ $# -gt 0 ]; do
    case $1 in --agent) [ $# -gt 1 ] || die "--agent needs a value"; agent=$2; shift 2 ;; *) die "unknown option: $1" ;; esac
  done
  [ -f "$dir/orca/dev-coordinator.md" ] || die "$dir does not have the kit. Use: setup.sh project"
  ! grep -qF "$pending" "$dir/AGENTS.md" || die "finish the setup of $dir first: setup.sh project"
  have "$orca" || die "Orca's command is missing. Open Orca, and install its command-line tool in the settings."
  "$orca" repo add --environment local --path "$dir" >/dev/null || die "Orca could not add $dir as a project."
  row done "Orca project" "$dir"
  name="$(basename "$dir") coordinator"
  "$orca" bot create --offer --environment local --name "$name" ${agent:+--agent "$agent"} \
    --purpose "Coordinate the SDLC workflow of the project in $dir: before anything else in every chat, read orca/dev-coordinator.md and AGENTS.md there, and follow them." ||
    die "Orca could not propose the bot. This works only in a chat inside Orca. Or create a bot yourself, and tell it: Read $dir/orca/dev-coordinator.md and follow it."
  row proposed "$name" "press Create bot on the card in this chat, then tell the bot what you want to build"
}

[ -f "$kit/AGENTS.md" ] || die "the kit files are missing next to this script. Install the skill again."
action=${1:-}; [ $# -eq 0 ] || shift
case $action in
  check)   cmd_check "$@" ;;
  install) cmd_install "$@" ;;
  project) cmd_project "$@" ;;
  update)  cmd_update "$@" ;;
  orca)    cmd_orca "$@" ;;
  *)       usage; [ -z "$action" ] || exit 1 ;;
esac
