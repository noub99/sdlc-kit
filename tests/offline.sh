#!/usr/bin/env bash
# Runs the whole workflow offline in throwaway folders. Needs git and jq; uses no network.
# Usage: tests/offline.sh [flow|races|setups]    without a part, all of them at the same time
set -uo pipefail
root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)
if [ $# -eq 0 ]; then
  logs=$(mktemp -d); trap 'rm -rf "$logs"' EXIT; all=0 pids=()
  for part in flow races setups; do "$0" "$part" >"$logs/$part" 2>&1 & pids+=("$part:$!"); done
  for x in "${pids[@]}"; do wait "${x#*:}" || all=1; echo "== ${x%%:*}"; cat "$logs/${x%%:*}"; done
  exit "$all"
fi
work=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$work"' EXIT
unset SDLC_AS SDLC_LIVE_URL
export SDLC_WAIT=0 GIT_CONFIG_GLOBAL="$work/gitconfig" GIT_CONFIG_NOSYSTEM=1
# Any call to GitHub or Orca is a mistake, unless a test expects it
mkdir "$work/bin"
printf '#!/bin/sh\necho "gh $*" >>"%s/gh-calls"\nexit 1\n' "$work" >"$work/bin/gh"
printf '#!/bin/sh\necho "$*" >>"%s/orca-calls"\n' "$work" >"$work/bin/orca"
chmod +x "$work/bin/"*; export PATH="$work/bin:$PATH"; unset ORCA_CLI_COMMAND

n=0 bad=0 out=""
ok()   { n=$((n + 1)); if out=$("${@:2}" 2>&1); then echo "ok   $1"; else bad=$((bad + 1)); echo "FAIL $1"; printf '%s\n' "$out" | sed 's/^/     /'; fi; }
no()   { n=$((n + 1)); if out=$("${@:3}" 2>&1); then bad=$((bad + 1)); echo "FAIL $1 (it worked, but must not)"
         elif printf '%s' "$out" | grep -qF -- "$2"; then echo "ok   $1"; else bad=$((bad + 1)); echo "FAIL $1 (wrong reason)"; printf '%s\n' "$out" | sed 's/^/     /'; fi; }
has()  { n=$((n + 1)); if printf '%s' "$out" | grep -qF -- "$2"; then echo "ok   $1"; else bad=$((bad + 1)); echo "FAIL $1: no \"$2\" in:"; printf '%s\n' "$out" | sed 's/^/     /'; fi; }
is()   { n=$((n + 1)); if [ "$2" = "$3" ]; then echo "ok   $1"; else bad=$((bad + 1)); echo "FAIL $1: \"$2\", not \"$3\""; fi; }
A="--as anthropic/opus-5.6" G="--as google/gemini"
flow=scripts/sdlc
labels() { $flow gh issue view "$1" --json labels,state --jq '.state + " " + ([.labels[].name] | sort | join(" "))'; }
put() { mkdir -p "$(dirname "$1")"; printf '%s\n' "$2" >"$1"; git add -A; git commit -q -m "$3"; }
review() { printf 'Not tested: none\nMerge risk: %s to undo\n' "${1:-easy}" >"$work/review.md"; }
tests='if [ -f test.sh ]; then sh test.sh; fi'
finished() {
  is "GitHub was never called" "$(cat "$work/gh-calls" 2>/dev/null)" ""
  echo "$n checks, $bad failed"; [ "$bad" = 0 ]; exit
}

# shellcheck disable=SC2086
if [ "$1" = flow ]; then
p="$work/My Project (1)"
ok  "setup" bash "$root/scripts/setup.sh" project "$p" --offline --vendors "anthropic, google" --test-cmd "$tests"
has "setup says to make backups" "BACK UP"
cd "$p" || exit 1
is  "everything is committed" "$(git status --porcelain)" ""
ok  "setup again changes nothing" bash "$root/scripts/setup.sh" project "$p" --offline
no  "setup for GitHub is refused" "works offline" bash "$root/scripts/setup.sh" project "$p"
no  "commits straight to main are refused" "only through a PR" sh -c 'git commit -q --allow-empty -m x && git push origin main'
git reset -q --hard origin/main
ok  "next, with no Issues" $flow next; has "next says it is offline" "works offline"; has "next is empty" "No open Issues"

# --- A plan ---
printf '## Goal\nGreet. "Quotes", $dollars and `ticks` stay.\n' >"$work/body.md"
ok  "new Issue" $flow new normal plan ready "Greeting" "$work/body.md" $A
is  "Issue labels" "$(labels 1)" "OPEN ready size:normal step:plan"
is  "body is kept" "$($flow gh issue view 1 --json body --jq .body)" "$(cat "$work/body.md")"
ok  "claim the plan" $flow claim 1 $A
no  "a second claim is refused" "already claimed" $flow claim 1 $G
git switch -q -c sdlc/issue-1-plan; put docs/sdlc/issue-1/plan.md plan "plan"; git push -q -u origin HEAD
no  "PR without a pushed branch" "is not pushed" $flow gh pr create --head nowhere --title x --body x
ok  "plan PR" $flow gh pr create --title "Plan: Greeting" --body "Refs #1"
no  "a second PR for the branch" "already an open PR" $flow gh pr create --title again --body "Refs #1"
ok  "submit the plan" $flow submit 1 2 $A
is  "plan waits for the owner" "$(labels 1)" "OPEN needs-owner size:normal step:plan"
no  "no merge without approval" "has not approved" $flow merge 2 $A
no  "no way around the gates" "Use: scripts/sdlc merge" $flow gh pr merge 2
ok  "owner approves the plan" $flow approve 2 "Yes, \"go\" with the plan" $A
ok  "merge the plan" $flow merge 2 $A
is  "ready for handoff" "$(labels 1)" "OPEN ready size:normal step:handoff"
git switch -q main; git pull -q; is "main has the plan" "$(cat docs/sdlc/issue-1/plan.md)" plan

# --- Handoff: a feature branch and two slices ---
ok  "claim handoff" $flow claim 1 $A
ok  "feature branch" git push -q origin origin/main:refs/heads/sdlc/feature-1
printf 'Parent: #1\n\nSay hello\n' >"$work/s1.md"; printf 'Depends on #3\n\nParent: #1\n\nSay bye\n' >"$work/s2.md"
ok  "slice 1" $flow new normal build ready "[S1] hello" "$work/s1.md" $A
ok  "slice 2" $flow new normal build blocked "[S2] bye" "$work/s2.md" $A
{ $flow gh issue view 1 --json body --jq .body; echo; echo "Depends on #3"; echo "Depends on #4"; } >"$work/parent.md"
ok  "parent body" $flow gh issue edit 1 --body-file "$work/parent.md"
ok  "parent waits" $flow move 1 finish blocked "sliced" $A

# --- Build in worktrees, tests and code by different vendors ---
git fetch -q; git worktree add -q -b sdlc/issue-3-hello "$work/w1" origin/sdlc/feature-1; cd "$work/w1" || exit 1
ok  "claim from a worktree" $flow claim 3 $A; has "the job is tests" "Write the failing tests"
put test.sh 'grep -q hello hello.txt' "failing test"; git push -q -u origin HEAD
ok  "hand over the tests" $flow tests 3 $A
no  "same vendor may not write the code" "another vendor writes the code" $flow claim 3 $A
ok  "other vendor writes the code" $flow claim 3 $G
ok  "slice PR" $flow gh pr create --base sdlc/feature-1 --title "Hello" --body "Refs #3"
ok  "submit the build" $flow submit 3 5 $G
no  "the coder may not check it" "another vendor checks it" $flow claim 3 $G
ok  "claim the check" $flow claim 3 $A
sha=$(git rev-parse HEAD); review
no  "PASS is refused while the checks fail" "automatic checks fail" $flow pass 5 "$sha" "$work/review.md" $A
no  "the log of the checks" "hello.txt" $flow gh pr checks 5
ok  "send back" $flow send-back 5 "$sha" "$work/review.md" $A
ok  "rework" $flow claim 3 $G; put hello.txt hello "code"; git push -q
ok  "submit again" $flow submit 3 5 $G
ok  "check again" $flow claim 3 $A
no  "PASS for an old commit" "changed" $flow pass 5 "$sha" "$work/review.md" $A
sha=$(git rev-parse HEAD)
git fetch -q origin pull/5/head; is "pull/5/head is the PR" "$(git rev-parse FETCH_HEAD)" "$sha"
ok  "verify" $flow verify
ok  "PASS" $flow pass 5 "$sha" "$work/review.md" $A; has "low risk needs no owner" "step:merge into sdlc/feature-1"
ok  "merge the slice" $flow merge 5 $A; has "slice 2 is unblocked" "Unblocked: #4"
is  "PR is merged" "$($flow gh pr view 5 --json state --jq .state)" MERGED
no  "no closing without a lesson" "Lesson" $flow close 3 $A
ok  "lesson" $flow gh issue comment 3 --body "**Lesson**
- Step: build"
ok  "close" $flow close 3 $A

# --- Slice 2 touches the same line as something merged meanwhile ---
cd "$p" || exit 1; git fetch -q
git switch -q -c sdlc/issue-4-bye origin/sdlc/feature-1; put hello.txt "hello, bye" "bye"; git push -q -u origin HEAD
ok  "claim slice 2" $flow claim 4 $G
ok  "PR 2" $flow gh pr create --base sdlc/feature-1 --title Bye --body "Refs #4"
ok  "submit without tests" $flow submit 4 6 --no-tests "only words" $G
git switch -q --detach origin/sdlc/feature-1; put hello.txt "hello there" "other"; git push -q origin HEAD:sdlc/feature-1
is  "conflict is seen" "$($flow gh pr view 6 --json mergeable --jq .mergeable)" CONFLICTING
no  "conflict stops update-branch" "conflicts" $flow gh pr update-branch 6
ok  "claim check 2" $flow claim 4 $A
ok  "PASS 2" $flow pass 6 "$(git rev-parse origin/sdlc/issue-4-bye)" "$work/review.md" $A
no  "conflict stops the merge" "merge conflict" $flow merge 6 $A
git switch -q sdlc/issue-4-bye; git merge -q origin/sdlc/feature-1 >/dev/null 2>&1; put hello.txt "hello there, bye" "solve"; git push -q
no  "new commits need a new check" "no PASS for this commit" $flow merge 6 $A
ok  "back to check" $flow move 4 check ready "new commits" $A; ok "claim" $flow claim 4 $A
ok  "PASS, hard to undo" sh -c "printf 'Not tested: none\nMerge risk: hard to undo\n' >'$work/hard.md'; $flow pass 6 $(git rev-parse HEAD) '$work/hard.md' $A"
has "then the owner decides" "the Checker wants the owner to decide"
ok  "owner approves" $flow approve 6 "ok" $A; ok "merge 2" $flow merge 6 $A; ok "close 2" $flow close 4 $A
is  "parent is ready" "$(labels 1)" "OPEN ready size:normal step:finish"

# --- Finish ---
git switch -q -c sdlc/issue-9-note origin/main; put docs/sdlc/glossary.md "| word |" "glossary"; git push -q -u origin HEAD
ok  "docs PR without an Issue" $flow gh pr create --title Glossary --body "words"
ok  "approve it" $flow approve 7 "fine" $A; ok "merge it" $flow merge 7 $A
ok  "claim finish" $flow claim 1 $A
ok  "feature PR" $flow gh pr create --head sdlc/feature-1 --title Greeting --body "Refs #1"
ok  "bring main in" $flow gh pr update-branch 8
git fetch -q; sha=$(git rev-parse origin/sdlc/feature-1)
ok  "PASS the feature" $flow pass 8 "$sha" "$work/review.md" $A
no  "the feature needs the owner" "it goes into main" $flow merge 8 $A
ok  "owner approves the feature" $flow approve 8 "I tried it, ship it" $A
ok  "merge the feature" $flow merge 8 $A; ok "close the parent" $flow close 1 $A
git switch -q main; git pull -q; is "main has the feature" "$(cat hello.txt)" "hello there, bye"
is  "PR files after the merge" "$($flow gh pr diff 8 --name-only | sort | tr '\n' ' ')" "hello.txt test.sh "
ok  "score" $flow score; has "score counts" "| google | 2 |"

# --- What the skills look up ---
is  "lessons" "$($flow gh issue list --state all --limit 1000 --json number,comments --jq '.[] | .number as $n | .comments[] | select(.body | startswith("**Lesson**")) | "#\($n) \(.author.login)"')" "#3 local"
is  "features since the last health check" "$($flow gh pr list --state merged --limit 1000 --json headRefName,mergedAt --jq '[.[] | select((.headRefName | startswith("sdlc/feature-")) and .mergedAt > "")] | length')" 1
is  "search in titles" "$($flow gh issue list --state closed --search '"greeting" in:title' --json number --jq '.[].number')" 1
is  "search by date" "$($flow gh issue list --state all --search 'updated:>=2999-01-01' --json number --jq length)" 0
no  "unknown commands say so" "Not available offline" $flow gh release list

finished; fi

# --- Races, stale claims, moving the folder ---
# shellcheck disable=SC2086
if [ "$1" = races ]; then
p="$work/races"; echo "Do it" >"$work/s1.md"
bash "$root/scripts/setup.sh" project "$p" --offline --vendors "anthropic, google" >/dev/null; cd "$p" || exit 1
for i in 1 2 3 4 5 6; do $flow new small build ready "race $i" "$work/s1.md" $A >/dev/null 2>&1 & done; wait
is  "parallel Issues get their own numbers" "$($flow gh issue list --json number --jq 'map(.number) | sort | join(" ")')" "1 2 3 4 5 6"
SDLC_WAIT=2 $flow claim 1 $A >"$work/c1" 2>&1 & SDLC_WAIT=2 $flow claim 1 $G >"$work/c2" 2>&1 & wait
is  "one of two claims wins" "$(cat "$work/c1" "$work/c2" | grep -c '^Claimed #1')" 1
no  "a fresh claim is not released" "24 quiet hours" $flow release 1 $A
ok  "unless the owner says so" $flow release 1 "free it" $A
mv "$p" "$work/moved"; cd "$work/moved" || exit 1
ok  "works after the folder moved" $flow next; ok "origin follows" git fetch origin
cp -R "$work/moved" "$work/copied"; (cd "$work/copied" && $flow next >/dev/null)
is  "a copied project has its own store" "$(git -C "$work/copied" remote get-url origin)" "$work/copied/.git/sdlc.git"
finished; fi

# --- Orca ---
if [ "$1" = setups ]; then
bash "$root/scripts/setup.sh" project "$work/moved" --offline --vendors anthropic >/dev/null
ok  "check knows the project is offline" bash "$root/scripts/setup.sh" check "$work/moved"; has "and says so" "works offline"
ok  "Orca bot" bash "$root/scripts/setup.sh" orca "$work/moved" --agent claude
out=$(cat "$work/orca-calls"); has "adds the project" "repo add --environment local --path $work/moved"; has "proposes the bot" "bot create --offer"

# --- An existing project with code, on another branch name, without protection ---
mkdir "$work/old"; cd "$work/old" || exit 1; git init -q -b trunk; echo code >app; git add .
git -c user.name=x -c user.email=x@x commit -q -m old
ok  "setup in existing code" bash "$root/scripts/setup.sh" project "$work/old" --offline --vendors anthropic --no-protect
is  "its branch is the main one" "$($flow gh repo view --json defaultBranchRef --jq .defaultBranchRef.name)" trunk
# --- Setup with GitHub still works; this gh only pretends ---
mkdir "$work/fake" "$work/hub"; git init -q --bare "$work/hub.git"
printf '#!/bin/sh\ncase "$*" in "api user --jq .login") echo me ;; esac\n' >"$work/fake/gh"; chmod +x "$work/fake/gh"
git -C "$work/hub" init -q -b main; git -C "$work/hub" remote add origin "$work/hub.git"
git -C "$work/hub" config user.name me; git -C "$work/hub" config user.email me@x
ok  "setup with GitHub" env PATH="$work/fake:$PATH" bash "$root/scripts/setup.sh" project "$work/hub" --vendors anthropic
is  "it is committed and pushed" "$(git -C "$work/hub.git" log --format=%s main)" "Add SDLC kit"
is  "without the setup note" "$(git -C "$work/hub.git" show main:AGENTS.md | grep -c 'Setup pending')" 0
no  "and it is not an offline project" "does not work offline" "$work/hub/scripts/sdlc-local" where
mkdir "$work/online"; cd "$work/online" || exit 1; git init -q; git remote add origin https://example.com/a/b.git
no  "a project on GitHub stays there" "already connected" bash "$root/scripts/setup.sh" project "$work/online" --offline

finished; fi
echo "There is no part $1." >&2; exit 1
