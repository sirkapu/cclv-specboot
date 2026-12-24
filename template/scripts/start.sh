#!/usr/bin/env bash
# start.sh — one-call session briefing for CC. Pulls, audits Lovable's commits, and
# prints only what a session needs, so CC doesn't have to open each file.
#
#   bash scripts/start.sh             pull, audit, brief
#   bash scripts/start.sh --no-pull   brief only

set -uo pipefail
cd "$(git rev-parse --show-toplevel)" || exit 1

STATE=control-center/build-state.md
STATE_MAX_BYTES=8000
AUDIT=0

if [[ "${1:-}" != "--no-pull" ]]; then
    before="$(git rev-parse HEAD)"
    if ! git rev-parse -q --verify '@{upstream}' >/dev/null 2>&1; then
        echo "Pull: skipped, $(git branch --show-current) has no upstream."
    elif [[ -n "$(git status --porcelain --untracked-files=no)" ]]; then
        git fetch -q
        echo "Pull: skipped, uncommitted changes. Behind upstream by $(git rev-list --count 'HEAD..@{upstream}') commit(s)."
    else
        if out="$(git pull --ff-only 2>&1)" || out="$(git pull --rebase 2>&1)"; then
            after="$(git rev-parse HEAD)"
            if [[ "$before" == "$after" ]]; then
                echo "Pull: up to date."
            else
                echo "Pull: $(git rev-list --count "$before..$after") new commit(s)."
                VERIFY_RANGE="$before..$after" bash scripts/verify-after-pull.sh --if-lovable || AUDIT=1
            fi
        else
            git rebase --abort >/dev/null 2>&1
            echo "Pull: FAILED. Resolve it before working:"
            printf '%s\n' "$out" | tail -5
            AUDIT=1
        fi
    fi
fi

echo ""
echo "== State ($STATE, NOW + last session)"
if [[ -f "$STATE" ]]; then
    # Everything up to the second "## Session" heading.
    awk '/^## Session/ && ++n == 2 {exit} {print}' "$STATE" | sed '/^$/d' | head -60 | cut -c1-500
    size=$(wc -c < "$STATE" | tr -d ' ')
    if (( size > STATE_MAX_BYTES )); then
        echo "! $STATE is $size bytes. Run: bash scripts/rotate-build-state.sh"
    fi
else
    echo "(missing)"
fi

list() { # list TITLE DIR
    local files
    files="$(find "$2" -maxdepth 1 -name '*.md' ! -name README.md ! -name TEMPLATE.md 2>/dev/null | sort)"
    [[ -n "$files" ]] && printf '\n== %s\n%s\n' "$1" "$files"
}
list "Unresolved LV blockers" control-center/lv-blockers
list "Open checklists" control-center/checklists

echo ""
echo "== Recent commits ($(git branch --show-current))"
git log --format='%h %ad %an: %s' --date=short -5
git status --short | head -10
exit $AUDIT
