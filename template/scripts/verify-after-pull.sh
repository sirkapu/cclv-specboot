#!/usr/bin/env bash
# verify-after-pull.sh — run right after `git pull` brings in Lovable's commits.
# Audits lane crossings in exactly what was pulled (per OWNERSHIP.md), then runs lint + build.
#
#   --if-lovable                 exit quietly when the range has no Lovable commits
#   VERIFY_RANGE=<base>..<tip>   audit this range instead (default: ORIG_HEAD..HEAD)
#   LOVABLE_AUTHOR_REGEX=<ERE>   override how Lovable's commits are recognised

set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib/lanes.sh
source "$SCRIPT_DIR/lib/lanes.sh"

# Colors
RED='\033[0;31m'
YELLOW='\033[1;33m'
GREEN='\033[0;32m'
RESET='\033[0m'

EXIT_CODE=0
ONLY_IF_LOVABLE=0
[[ "${1:-}" == "--if-lovable" ]] && ONLY_IF_LOVABLE=1

# Lovable's commits are authored by its GitHub app: lovable-dev[bot], which raw git log
# shows as gpt-engineer-app[bot] (its earlier name); scaffold commits may read "Lovable".
# On GitHub Enterprise Server it's <your-app-name>[bot] — set LOVABLE_AUTHOR_REGEX.
# Edit commits also carry an X-Lovable-Edit-ID trailer.
LOVABLE_AUTHOR_REGEX="${LOVABLE_AUTHOR_REGEX:-gpt-engineer-app\[bot\]|lovable-dev\[bot\]|^Lovable$}"

cd "$(git rev-parse --show-toplevel)" || exit 1

# 1. Determine the commit range to audit
if [[ -n "${VERIFY_RANGE:-}" ]]; then
    RANGE="$VERIFY_RANGE"
elif git rev-parse -q --verify ORIG_HEAD >/dev/null && [[ "$(git rev-parse ORIG_HEAD)" != "$(git rev-parse HEAD)" ]]; then
    RANGE="ORIG_HEAD..HEAD"
elif git rev-parse -q --verify HEAD~1 >/dev/null; then
    RANGE="HEAD~1..HEAD"
    echo -e "${YELLOW}No pull to audit (ORIG_HEAD missing or equal to HEAD); auditing the last commit only. Set VERIFY_RANGE to audit more.${RESET}"
else
    RANGE="HEAD"
fi
if ! git rev-list "$RANGE" >/dev/null 2>&1; then
    echo -e "${RED}Invalid commit range: $RANGE${RESET}"
    exit 1
fi
BASE=""
[[ "$RANGE" == *..* ]] && BASE="${RANGE%%..*}"
echo "Auditing commit range: $RANGE"

# Judge the pulled commits by the lane map as it was before them, so a commit
# can't move its own lanes. Fall back to the working-tree copy.
OWNERSHIP_FILE=OWNERSHIP.md
if [[ -n "$BASE" ]] && git cat-file -e "$BASE:OWNERSHIP.md" 2>/dev/null; then
    OWNERSHIP_FILE="$(mktemp)"
    git show "$BASE:OWNERSHIP.md" > "$OWNERSHIP_FILE"
    trap 'rm -f "$OWNERSHIP_FILE"' EXIT
fi
if ! lanes_load "$OWNERSHIP_FILE"; then
    echo -e "${RED}Cannot audit lanes without OWNERSHIP.md.${RESET}"
    exit 1
fi

is_lovable_commit() {
    if git log -1 --format='%an' "$1" | grep -Eq "$LOVABLE_AUTHOR_REGEX"; then
        return 0
    fi
    git log -1 --format='%B' "$1" | grep -q '^X-Lovable-Edit-ID:'
}

# Files a commit itself changed. For merges, only what the merge resolved (--cc),
# so files merged in from the other side are not attributed to the merge's author.
commit_files() {
    if [[ -n "$(git rev-list --no-walk --min-parents=2 "$1")" ]]; then
        git -c core.quotePath=false diff-tree --no-commit-id --name-only -r --cc "$1"
    else
        git -c core.quotePath=false diff-tree --no-commit-id --name-only -r --root "$1"
    fi
}

# The CC-owned part of AGENTS.md, between the CCLV markers.
cclv_block() {
    awk '/<!-- CCLV:BEGIN -->/ {f = 1} f {print} /<!-- CCLV:END -->/ {f = 0}'
}

# edits_cclv_block SHA — succeed if the commit itself changed the CCLV block, i.e. its
# block differs from every parent's (a merge that keeps one side's block didn't edit it).
# Judged per commit, so other commits' block edits in the same pull are not blamed on it.
edits_cclv_block() {
    local block parents parent
    block="$(git show "$1:AGENTS.md" 2>/dev/null | cclv_block)"
    parents="$(git rev-list --no-walk --parents "$1" | cut -s -d' ' -f2-)"
    if [[ -z "$parents" ]]; then
        [[ -n "$block" ]]
        return
    fi
    for parent in $parents; do
        [[ "$block" == "$(git show "$parent:AGENTS.md" 2>/dev/null | cclv_block)" ]] && return 1
    done
    return 0
}

# 2. Split changed files by who committed them
LV_FILES=""; OTHER_FILES=""; LV_COMMITS=0; ALL_COMMITS=0; CCLV_EDITS=""
for sha in $(git rev-list "$RANGE"); do
    ALL_COMMITS=$((ALL_COMMITS+1))
    if is_lovable_commit "$sha"; then
        LV_COMMITS=$((LV_COMMITS+1))
        files="$(commit_files "$sha")"
        LV_FILES+=$'\n'"$files"
        if grep -qx 'AGENTS.md' <<< "$files" && edits_cclv_block "$sha"; then
            CCLV_EDITS+=" $(git rev-parse --short "$sha")"
        fi
    else
        OTHER_FILES+=$'\n'"$(commit_files "$sha")"
    fi
done
LV_FILES=$(printf '%s\n' "$LV_FILES" | sed '/^$/d' | sort -u)
OTHER_FILES=$(printf '%s\n' "$OTHER_FILES" | sed '/^$/d' | sort -u)
if [[ $ONLY_IF_LOVABLE -eq 1 && $LV_COMMITS -eq 0 ]]; then
    echo "No Lovable commits to audit."
    exit 0
fi
echo "Commits in range: $ALL_COMMITS ($LV_COMMITS by Lovable)"
echo ""

# 3. Audit lane crossings
echo "==> Auditing lane crossings..."
CROSSINGS=0; UNMAPPED=0
while IFS= read -r file; do
    [[ -z "$file" ]] && continue
    owners=$(lane_owner "$file")
    if [[ -z "$owners" ]]; then
        echo -e "${YELLOW}  ? No OWNERSHIP.md row:${RESET} $file (touched by Lovable) — add a row"
        UNMAPPED=$((UNMAPPED+1))
    elif [[ "$file" == "AGENTS.md" ]]; then
        if [[ -n "$CCLV_EDITS" ]]; then
            echo -e "${RED}  ⚠ Lane crossing:${RESET} AGENTS.md — Lovable edited the CCLV block (CC-owned) in:$CCLV_EDITS"
            CROSSINGS=$((CROSSINGS+1))
            EXIT_CODE=1
        else
            echo -e "${GREEN}  ✓ AGENTS.md:${RESET} Lovable updated its own part; the CCLV block is intact"
        fi
    elif ! lane_allows "$owners" LV; then
        echo -e "${RED}  ⚠ Lane crossing:${RESET} $file (owner: $owners) — touched by Lovable"
        CROSSINGS=$((CROSSINGS+1))
        EXIT_CODE=1
    fi
done <<< "$LV_FILES"

while IFS= read -r file; do
    [[ -z "$file" ]] && continue
    owners=$(lane_owner "$file")
    if [[ "$owners" == "Human" ]]; then
        echo -e "${RED}  ⚠ Never commit:${RESET} $file (Human-only file)"
        EXIT_CODE=1
    elif [[ -n "$owners" ]] && ! lane_allows "$owners" CC; then
        echo -e "${YELLOW}  ~ LV-owned file changed outside Lovable:${RESET} $file (owner: $owners) — log it under Lane Crossings if it was CC"
    fi
done <<< "$OTHER_FILES"

if [[ $LV_COMMITS -eq 0 ]]; then
    echo "  (no Lovable commits in range — only non-Lovable changes were checked)"
elif [[ $CROSSINGS -eq 0 ]]; then
    echo -e "${GREEN}  ✓ No Lovable lane crossings detected.${RESET}"
fi
echo ""

# 4/5. Lint + build (bun when the project uses it, npm otherwise). A pass prints one
# line; only a failure prints its log, so a clean run stays cheap to read.
PM=npm
if [[ -f bun.lock || -f bun.lockb ]] && command -v bun >/dev/null 2>&1; then
    PM=bun
fi
# With ESLint, lint only the files in the range: many Lovable projects start with lint
# errors, and an audit that is always red stops meaning anything.
LINT_FILES=()
while IFS= read -r file; do
    [[ "$file" =~ \.(ts|tsx|js|jsx)$ && -f "$file" ]] && LINT_FILES+=("$file")
done <<< "$LV_FILES"$'\n'"$OTHER_FILES"
run_task() {
    if [[ "$1" == lint && -x node_modules/.bin/eslint ]] && grep -Eq '"lint": *"eslint' package.json; then
        [[ ${#LINT_FILES[@]} -eq 0 ]] || node_modules/.bin/eslint --quiet --no-warn-ignored "${LINT_FILES[@]}"
    else
        $PM run "$1"
    fi
}
TASK_LOG="$(mktemp)"
trap 'rm -f "$TASK_LOG"; [[ "$OWNERSHIP_FILE" == OWNERSHIP.md ]] || rm -f "$OWNERSHIP_FILE"' EXIT
if [[ -f package.json && ! -d node_modules ]]; then
    echo -e "${YELLOW}  ~ Lint and build skipped: node_modules is missing. Install dependencies and re-run.${RESET}"
    EXIT_CODE=1
else
    for task in lint build; do
        if [[ -f package.json ]] && grep -q "\"$task\":" package.json; then
            if run_task "$task" > "$TASK_LOG" 2>&1; then
                echo -e "${GREEN}  ✓ $task passed.${RESET}"
            else
                echo -e "${RED}  ✗ $task failed. Last lines:${RESET}"
                tail -30 "$TASK_LOG"
                EXIT_CODE=1
            fi
        fi
    done
fi
echo ""

# 6. Summary
if [[ $EXIT_CODE -eq 0 ]]; then
    echo -e "${GREEN}==> Verify passed. Safe to wire frontend.${RESET}"
else
    echo -e "${RED}==> Verify found issues. Address before wiring frontend.${RESET}"
    echo "    - Lane crossings: review each file's diff, decide revert vs accept (base.md §11)."
    echo "    - Lint/build failures: fix root cause."
fi
[[ $UNMAPPED -gt 0 ]] && echo "    - $UNMAPPED Lovable-touched file(s) have no OWNERSHIP.md row — add rows."

exit $EXIT_CODE
