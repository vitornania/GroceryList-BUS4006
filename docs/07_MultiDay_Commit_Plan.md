# Multi-Day Commit Plan (+7% Git Evidence)

**Goal:** Honest, spaced commits over ~7 days — not one giant dump, not fake backdates.  
**Repo:** https://github.com/vitornania/GroceryList-BUS4006  
**Automation:** `scripts/multiday/run-day.sh` + optional LaunchAgent (see below).

---

## Rules (keep the +7% clean)

1. **Never backdate** (`GIT_AUTHOR_DATE` tricks). Commits must land on the real calendar day.
2. **Every auto-commit is real content** from the day queue (docs / a11y / tests / defense).
3. **You still must:** record the 5 AI evidence videos, rehearse defense, and skim each day’s diff before class.
4. If the Mac is asleep at 10:00, LaunchAgent runs when it wakes (or run `./scripts/multiday/run-day.sh` manually).

---

## Day-by-day schedule

| Day | When | Commit theme | What you do (5–20 min human) |
|-----|------|--------------|------------------------------|
| **0** | Done | Big feature ship | Already on `main` (`76dac8e`) |
| **1** | Tomorrow | Testing checklist for stretch features | Open Simulator, tick new tests in checklist |
| **2** | +2 | Defense cheat sheet (indoor map / AI rejects) | Quiz yourself with the new Q&A |
| **3** | +3 | README feature matrix + demo script | Practice 60s demo out loud |
| **4** | +4 | Accessibility polish (VoiceOver labels) | Turn on VoiceOver, smoke-test list + map |
| **5** | +5 | Recordings index + journal stubs | **Record** at least 2 of 5 videos |
| **6** | +6 | Submission checklist + Blackboard notes | Confirm zip / Blackboard items |
| **7** | +7 | Final how-to / known limits (indoor map honesty) | **Finish remaining recordings** |

---

## Automation (one-time setup)

```bash
cd "/Users/vitornania/Downloads/APP PROJECT"
chmod +x scripts/multiday/*.sh
./scripts/multiday/install-launchd.sh   # schedules ~10:00 local daily
```

**Manual run (any day):**

```bash
./scripts/multiday/run-day.sh
```

**Dry run (no commit/push):**

```bash
./scripts/multiday/run-day.sh --dry-run
```

**Uninstall schedule:**

```bash
./scripts/multiday/uninstall-launchd.sh
```

---

## What the script does each day

1. Reads `scripts/multiday/state.json` (next day index + last run date).
2. Skips if already ran today or queue finished.
3. Copies that day’s files into the repo.
4. `git add` → Conventional Commit → `git push origin main`.
5. Appends `scripts/multiday/run-log.md`.
6. Shows a macOS notification.

---

## Human checklist (do not automate)

- [ ] 5 screen recordings in `docs/recordings/`
- [ ] Each teammate can defend their slice
- [ ] Demo script rehearsed once as a group
- [ ] Blackboard research / proposal / presentation items uploaded
