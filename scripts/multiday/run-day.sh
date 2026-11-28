#!/usr/bin/env bash
# Apply the next queued multi-day commit (honest date — no GIT_AUTHOR_DATE).
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
STATE="$SCRIPT_DIR/state.json"
QUEUE="$SCRIPT_DIR/queue.json"
LOG="$SCRIPT_DIR/run-log.md"
DAYS_DIR="$SCRIPT_DIR/days"
DRY_RUN=0

if [[ "${1:-}" == "--dry-run" ]]; then
  DRY_RUN=1
fi

cd "$ROOT"

if [[ ! -f "$STATE" || ! -f "$QUEUE" ]]; then
  echo "Missing state.json or queue.json" >&2
  exit 1
fi

TODAY="$(date +%F)"
NEXT_INDEX="$(python3 -c "import json; print(json.load(open('$STATE'))['next_index'])")"
LAST_RUN="$(python3 -c "import json; print(json.load(open('$STATE')).get('last_run_date') or '')")"
QUEUE_LEN="$(python3 -c "import json; print(len(json.load(open('$QUEUE'))))")"

if [[ "$NEXT_INDEX" -gt "$QUEUE_LEN" ]]; then
  echo "Queue finished (next_index=$NEXT_INDEX > $QUEUE_LEN). Nothing to do."
  exit 0
fi

if [[ "$LAST_RUN" == "$TODAY" ]]; then
  echo "Already ran today ($TODAY). Skipping."
  exit 0
fi

# 1-based day id in queue → 0-based array index
ARRAY_IDX=$((NEXT_INDEX - 1))
SLUG="$(python3 -c "import json; print(json.load(open('$QUEUE'))[$ARRAY_IDX]['slug'])")"
MESSAGE="$(python3 -c "import json; print(json.load(open('$QUEUE'))[$ARRAY_IDX]['message'])")"

DAY_SRC="$DAYS_DIR/$SLUG"
if [[ ! -d "$DAY_SRC" ]]; then
  echo "Missing day payload: $DAY_SRC" >&2
  exit 1
fi

echo "=== Multi-day commit ==="
echo "Date:    $TODAY"
echo "Day:     $NEXT_INDEX / $QUEUE_LEN"
echo "Slug:    $SLUG"
echo "Message: $MESSAGE"
echo "Dry-run: $DRY_RUN"

# Copy payload files (preserve relative paths under day folder)
# Skip helper .snippet.md / .md notes that are not meant for the repo root
while IFS= read -r -d '' SRC; do
  REL="${SRC#"$DAY_SRC"/}"
  case "$REL" in
    apply.sh|*.snippet.md|patches/*) continue ;;
  esac
  DEST="$ROOT/$REL"
  if [[ "$DRY_RUN" -eq 1 ]]; then
    echo "Would copy: $REL"
  else
    mkdir -p "$(dirname "$DEST")"
    cp "$SRC" "$DEST"
    echo "Copied: $REL"
  fi
done < <(find "$DAY_SRC" -type f -print0)

# Optional day-specific Swift patch hooks
PATCH_HOOK="$DAY_SRC/apply.sh"
if [[ -f "$PATCH_HOOK" ]]; then
  if [[ "$DRY_RUN" -eq 1 ]]; then
    echo "Would run: $PATCH_HOOK"
  else
    chmod +x "$PATCH_HOOK"
    ROOT="$ROOT" bash "$PATCH_HOOK"
  fi
fi

if [[ "$DRY_RUN" -eq 1 ]]; then
  echo "Dry run complete — no commit."
  exit 0
fi

git add -A

if git diff --cached --quiet; then
  echo "No file changes after copy — still advancing state (empty day guard)."
else
  git commit -m "$(cat <<EOF
$MESSAGE

Multi-day evidence day $NEXT_INDEX ($SLUG).
EOF
)"
  if git remote get-url origin >/dev/null 2>&1; then
    git push origin HEAD
  else
    echo "No origin remote — commit kept local."
  fi
fi

python3 - <<PY
import json
from pathlib import Path
state_path = Path("$STATE")
state = json.loads(state_path.read_text())
state["next_index"] = int(state["next_index"]) + 1
state["last_run_date"] = "$TODAY"
state_path.write_text(json.dumps(state, indent=2) + "\n")
log = Path("$LOG")
line = f"- **$TODAY** — day $NEXT_INDEX \`$SLUG\` — $MESSAGE\n"
if log.exists():
    log.write_text(log.read_text() + line)
else:
    log.write_text("# Multi-day run log\n\n" + line)
PY

# Commit state/log bump so next machine knows progress
git add "$STATE" "$LOG"
if ! git diff --cached --quiet; then
  git commit -m "chore(multiday): mark day $NEXT_INDEX ($SLUG) complete"
  if git remote get-url origin >/dev/null 2>&1; then
    git push origin HEAD
  fi
fi

osascript -e "display notification \"$MESSAGE\" with title \"GroceryList day $NEXT_INDEX committed\"" 2>/dev/null || true
echo "Done. next_index is now $(python3 -c "import json; print(json.load(open('$STATE'))['next_index'])")"
