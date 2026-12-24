#!/usr/bin/env bash
# rotate-build-state.sh [KEEP] — keep the newest KEEP sessions (default 3) in
# build-state.md and move older ones, unchanged, to the top of build-state-archive.md.

set -euo pipefail
cd "$(git rev-parse --show-toplevel)"

KEEP="${1:-3}"
[[ "$KEEP" =~ ^[1-9][0-9]*$ ]] || { echo "Usage: rotate-build-state.sh [KEEP]"; exit 1; }
STATE=control-center/build-state.md
ARCHIVE=control-center/build-state-archive.md
total=$(grep -c '^## Session' "$STATE" || true)
if (( total <= KEEP )); then
    echo "Nothing to rotate: $total session(s) in $STATE."
    exit 0
fi

old="$(mktemp)"; new="$(mktemp)"; arch="$(mktemp)"
trap 'rm -f "$old" "$new" "$arch"' EXIT
awk -v keep="$KEEP" '/^## Session/ {n++} n > keep' "$STATE" > "$old"
awk -v keep="$KEEP" '/^## Session/ {n++} n <= keep' "$STATE" > "$new"
{
    printf '# Build State archive\n\nOlder sessions, newest first. Not read at session start.\n\n'
    cat "$old"
    if [[ -f "$ARCHIVE" ]]; then
        echo ""
        awk '/^## Session/ {f = 1} f' "$ARCHIVE"
    fi
} > "$arch"
cat "$arch" > "$ARCHIVE"
cat "$new" > "$STATE"
echo "Moved $((total - KEEP)) session(s) to $ARCHIVE; $STATE keeps $KEEP."
