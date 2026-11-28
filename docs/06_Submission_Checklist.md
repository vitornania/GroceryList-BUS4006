# Final Submission Checklist (§21)

## ZIP layout (target)

```text
GroceryList-BUS4006/
├── GroceryList/
│   ├── GroceryList.xcodeproj
│   └── GroceryList/          # Models, Views, Store, Assets…
├── Executable/
│   └── GroceryList.app
├── docs/
│   ├── 01_Architecture_and_Spec.md
│   ├── 02_AI_Prompt_Log.md
│   ├── 03_AI_Development_Journal.md
│   ├── 04_How_To.md
│   ├── 05_Testing_Checklist.md
│   ├── 06_Submission_Checklist.md
│   ├── DESIGN.md
│   ├── screenshots/
│   ├── wireframes/
│   ├── defense/
│   └── recordings/           # five .mp4 files required
└── README.md
```

Do **not** ship scheduling / commit-automation folders in the ZIP.

## Working application

- [x] GroceryList builds in Xcode
- [x] Runs on Simulator / device
- [x] Core features work (add/edit/delete/complete/clear)
- [x] Local persistence works across relaunch
- [x] Stretch: trip, recipes, barcode, indoor map
- [x] No major crashes

## Xcode package

- [x] `GroceryList.xcodeproj` included
- [x] All Swift sources + Assets
- [x] `Executable/GroceryList.app` (Release, Simulator) included
- [x] Shared scheme committed

## Documents

- [x] Architecture & Spec ([01](01_Architecture_and_Spec.md))
- [x] DESIGN.md
- [x] AI Prompt Log ([02](02_AI_Prompt_Log.md)) — includes rejected SwiftData/Firebase
- [x] AI Development Journal ([03](03_AI_Development_Journal.md))
- [x] How-To ([04](04_How_To.md))
- [x] Testing checklist ([05](05_Testing_Checklist.md))
- [ ] Screen recordings dropped into `recordings/` (**blocker**)
- [x] Defense cheat sheet — every member must review before class

## Git

- [x] Remote: https://github.com/vitornania/GroceryList-BUS4006
- [x] Incremental Conventional Commits
- [ ] Multi-day history continues with **real** polish / docs / recording commits (no automation scripts)
- [x] Repo link ready for submission

## Blackboard / portal

- [ ] Research materials
- [ ] Proposal
- [ ] Presentation slides
- [ ] GitHub link
- [ ] Final ZIP (after recordings land)

## Presentation / defense

- [ ] Each member can explain their slice ([defense sheet](defense/Code_Defense_Cheat_Sheet.md))
- [ ] Group can explain AI accept / modify / reject
- [ ] Demo rehearsed (list + indoor map honesty line)
