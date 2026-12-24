#!/usr/bin/env bash
# selftest.sh — install the kit into throwaway repos and check that it works.
# Run before every release: bash bin/selftest.sh

set -uo pipefail
KIT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
FAILS=0
ok()  { echo "  ok    $1"; }
bad() { echo "  FAIL  $1"; FAILS=$((FAILS+1)); }
check() { local label="$1"; shift; if "$@" >/dev/null 2>&1; then ok "$label"; else bad "$label"; fi; }
refute() { local label="$1"; shift; if "$@" >/dev/null 2>&1; then bad "$label"; else ok "$label"; fi; }
bytes() { cat "$@" | wc -c | tr -d ' '; }
budget() { if (( $2 <= $3 )); then ok "$1: $2 of $3"; else bad "$1: $2, over $3"; fi; }
commit() { # commit AUTHOR MESSAGE — commit everything in the current repo
    git add -A && git -c user.name="$1" -c user.email=t@example.com commit -qm "$2"
}

# --- Context budgets (bytes; about 4 bytes per token) -------------------------
# Raise one only on purpose: these files are paid for in every session or message.
make_repo() { # make_repo DIR STACK
    mkdir -p "$1/src" && cd "$1" && git init -q -b main
    if [[ "$2" == tanstack-start ]]; then
        echo '{"dependencies":{"@tanstack/react-start":"1"}}' > package.json
        printf '<!-- LOVABLE:BEGIN -->\nlovable notes\n<!-- LOVABLE:END -->\nrule\n' > AGENTS.md
    else
        echo '{}' > package.json; touch vite.config.ts index.html; mkdir -p src/pages; touch src/App.tsx
    fi
    commit dev init
}

for stack in tanstack-start vite-edge; do
    echo "== $stack"
    repo="$WORK/$stack"
    make_repo "$repo" "$stack"
    bash "$KIT/bin/install.sh" --name 'A & B / "C" \1' --tagline 'Tag|line' --audience 'People' \
        --language Spanish --lovable-id abc-123 "$repo" > "$WORK/out" 2>&1 || bad "installer exit code"
    check "stack detected" grep -q "Stack: $stack (detected)" "$WORK/out"
    refute "no placeholders left" grep -rqE '\{\{[A-Z_]+\}\}' CLAUDE.md AGENTS.md OWNERSHIP.md .env.example control-center ai-specs
    refute "no stack markers left" grep -rq 'cclv:stack' CLAUDE.md control-center
    check "special characters kept" grep -qF 'A & B / "C" \1' CLAUDE.md
    check "cw-reviewer linked" test -e .claude/agents/cw-reviewer.md
    refute "no broken skill links" bash -c 'find .claude -type l ! -exec test -e {} \; -print | grep .'
    before="$(cat AGENTS.md CLAUDE.md | cksum)"
    bash "$KIT/bin/install.sh" "$repo" >/dev/null 2>&1
    check "second run changes nothing" test "$before" = "$(cat AGENTS.md CLAUDE.md | cksum)"

    budget "CC, every session (CLAUDE.md + CCLV block)" \
        "$(( $(bytes CLAUDE.md) + $(awk '/CCLV:BEGIN/{f=1} f; /CCLV:END/{f=0}' AGENTS.md | wc -c) ))" 8500
    budget "skill and agent descriptions" "$(grep -h -m1 '^description:' ai-specs/skills/*/SKILL.md ai-specs/agents/*.md | wc -c | tr -d ' ')" 2400
    budget "LV Project Instructions (max 10000)" \
        "$(awk 'c==0 && /-->/ {c=1; next} c==1' control-center/lovable-knowledge.md | wc -m | tr -d ' ')" 6500

    # Every backticked repo path in the docs exists (paths with [NAME], <x>, * are patterns).
    missing="$(grep -rhoE '`(scripts|docs|control-center|ai-specs)/[A-Za-z0-9_./-]+\.(md|sh)`' CLAUDE.md AGENTS.md docs ai-specs control-center src/contracts \
        | tr -d '`' | sort -u | while read -r p; do [[ -e "$p" ]] || echo "$p"; done \
        | grep -vE 'build-state-archive|regression-suite|YYYY' || true)"
    if [[ -z "$missing" ]]; then ok "doc paths exist"; else bad "doc paths missing: $missing"; fi
    for skill in $(grep -rhoE '`[a-z]+(-[a-z]+)+`' CLAUDE.md docs control-center ai-specs | tr -d '`' | sort -u | grep -E '^(lv|cw|kb|spec|contract|code|update|bootstrap|verify)-' ); do
        case "$skill" in cw-reviewer|lv-prompts|lv-responses|lv-blockers|cw-briefs|cw-reports) continue ;; esac
        [[ -d "ai-specs/skills/$skill" ]] || bad "docs name a missing skill: $skill"
    done

    owner() { bash scripts/lib/lanes.sh "$1" | cut -f1; }
    check "ui/ is LV's" test "$(owner src/components/ui/button.tsx)" = LV
    check "components are CC's" test "$(owner src/components/Hero.tsx)" = CC
    check "unlisted src/ falls back to CC" test "$(owner src/features/x.ts)" = CC
    check ".env.local is Human" test "$(owner .env.local)" = Human
    if [[ "$stack" == tanstack-start ]]; then
        check "server function beats folder" test "$(owner src/components/x/y.functions.ts)" = LV
        check "auth callback is LV's" test "$(owner src/routes/auth.callback.tsx)" = LV
        check "authors route is CC's" test "$(owner src/routes/authors.tsx)" = CC
        check "Lovable's AGENTS.md notes kept" grep -q 'lovable notes' AGENTS.md
    else
        check "edge function is LV's" test "$(owner supabase/functions/x/index.ts)" = LV
    fi

    # Session start: pull, audit, brief. A bare origin plays Lovable's synced branch.
    commit dev "install kit"
    git init -q --bare -b main "$WORK/$stack.git"
    git remote add origin "$WORK/$stack.git" && git push -qu origin main
    git clone -q "$WORK/$stack.git" "$WORK/$stack-lv"
    # package.json has no lint/build scripts here; node_modules only has to exist.
    mkdir -p node_modules
    ( cd "$WORK/$stack-lv" && mkdir -p src/components/ui && echo 1 > src/components/ui/a.tsx && commit 'gpt-engineer-app[bot]' ui && git push -q )
    bash scripts/start.sh > "$WORK/out" 2>&1; code=$?
    check "start.sh passes an in-lane LV commit" test $code -eq 0
    check "start.sh prints NOW" grep -q '^## NOW' "$WORK/out"
    check "start.sh ran the audit" grep -q 'No Lovable lane crossings' "$WORK/out"
    ( cd "$WORK/$stack-lv" && echo 1 > src/components/Hero.tsx && commit 'gpt-engineer-app[bot]' hero && git push -q )
    bash scripts/start.sh > "$WORK/out" 2>&1; code=$?
    check "start.sh flags an LV crossing" test $code -ne 0
    check "crossing names the file" grep -q 'src/components/Hero.tsx' "$WORK/out"
    bash scripts/start.sh > "$WORK/out" 2>&1; code=$?
    check "quiet when up to date" test $code -eq 0
    ( cd "$WORK/$stack-lv" && echo 2 > src/x.ts && commit dev x && git push -q )
    bash scripts/start.sh > "$WORK/out" 2>&1
    check "no audit without LV commits" grep -q 'No Lovable commits to audit' "$WORK/out"
    echo dirty >> CLAUDE.md
    check "dirty tree isn't pulled" bash -c 'bash scripts/start.sh | grep -q "skipped, uncommitted"'
    git checkout -q CLAUDE.md
    budget "start.sh output" "$(bash scripts/start.sh --no-pull | wc -c | tr -d ' ')" 2500

    # A failing build shows its log; a passing one is a single line.
    echo '{"scripts":{"build":"echo NOISE","lint":"echo LINTERR; exit 1"}}' > package.json
    VERIFY_RANGE=HEAD~1..HEAD bash scripts/verify-after-pull.sh > "$WORK/out" 2>&1; code=$?
    check "failing lint fails the audit" test $code -ne 0
    check "failure prints its log" grep -q LINTERR "$WORK/out"
    refute "success stays quiet" grep -q NOISE "$WORK/out"

    # ESLint projects: only the files in the range are linted, so old errors don't count.
    echo '{"scripts":{"lint":"eslint ."}}' > package.json
    mkdir -p node_modules/.bin
    printf '#!/bin/sh\necho "ARGS $*"; case "$*" in *bad.ts*) exit 1;; esac\n' > node_modules/.bin/eslint
    chmod +x node_modules/.bin/eslint
    echo 1 > src/bad.ts; commit dev bad; echo 1 > src/good.ts; commit dev good
    VERIFY_RANGE=HEAD~1..HEAD bash scripts/verify-after-pull.sh > "$WORK/out" 2>&1; code=$?
    check "old lint errors don't fail the audit" test $code -eq 0
    VERIFY_RANGE=HEAD~2..HEAD bash scripts/verify-after-pull.sh > "$WORK/out" 2>&1; code=$?
    check "new lint errors do" test $code -ne 0

    # Rotation keeps the newest sessions and loses nothing.
    { printf '# B\n\n## NOW\n- x\n\n'; for i in 6 5 4 3 2 1; do printf '## Session %s\n- did %s\n\n' "$i" "$i"; done; } > control-center/build-state.md
    bash scripts/rotate-build-state.sh 4 >/dev/null; bash scripts/rotate-build-state.sh >/dev/null
    check "rotation keeps 3" test "$(grep -c '^## Session' control-center/build-state.md)" -eq 3
    check "NOW survives rotation" grep -q '^## NOW' control-center/build-state.md
    check "archive in order" test "$(grep '^## Session' control-center/build-state-archive.md | tr -d '\n')" = '## Session 3## Session 2## Session 1'

    # Spec Kit split.
    mkdir -p specs/001-x
    lvpath=supabase/functions/x/index.ts; [[ "$stack" == tanstack-start ]] && lvpath=src/lib/x.functions.ts
    printf -- "- [ ] T001 Endpoint in $lvpath\n- [ ] T002 UI in src/components/X.tsx\n" > specs/001-x/tasks.md
    check "spec-lanes: LV" test "$(bash scripts/spec-lanes.sh --ids LV)" = T001
    check "spec-lanes: CC" test "$(bash scripts/spec-lanes.sh --ids CC)" = T002
done

echo ""
for f in "$KIT"/bin/*.sh "$KIT"/template/scripts/*.sh "$KIT"/template/scripts/lib/*.sh; do
    check "bash syntax: ${f#"$KIT"/}" bash -n "$f"
done
echo ""
if [[ $FAILS -eq 0 ]]; then echo "All checks passed."; else echo "$FAILS check(s) failed."; exit 1; fi
