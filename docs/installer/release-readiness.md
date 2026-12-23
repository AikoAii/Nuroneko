# Nuroneko Installer — Release Readiness & Test Matrix (PLAN-11)

## Test Coverage Matrix

| Area | Automated / Mock Test | Live VM / Hardware Test |
| :--- | :--- | :--- |
| Arch Linux (`systemd`) adapter & service mapping | **Passed** (`test-plan02.sh`, `test-plan08.sh`) | **Not yet run in live VM** |
| Artix Linux (`dinit`) adapter & service mapping | **Passed** (`test-plan02.sh`, `test-plan08.sh`) | **Not yet run in live VM** |
| Artix Linux (`OpenRC`) adapter & service mapping | **Passed** (`test-plan02.sh`, `test-plan08.sh`) | **Not yet run in live VM** |
| Artix Linux (`runit`) adapter & service mapping | **Passed** (`test-plan02.sh`, `test-plan08.sh`) | **Not yet run in live VM** |
| Gum TUI & CLI fallback (`80x24` header safety) | **Passed** (`test-plan03.sh`) | Manual TTY walkthrough pending |
| Read-only System Info & 5 offline docs | **Passed** (`test-plan04.sh`) | Manual TTY walkthrough pending |
| 4 profiles (`minimal`, `recommended`, `full`, `custom`) | **Passed** (`test-plan05.sh`) | Live install pending |
| Catalog schema (13 cols, unique IDs, no Signal) | **Passed** (`test-plan06.sh`) | Pending owner resolution of `OD-1`..`OD-3` |
| Deterministic resolver & `multilib`/`lib32` checks | **Passed** (`test-plan07.sh`) | Live pacman resolution pending |
| Allowlist deploy, root guard, DM migration gate | **Passed** (`test-plan08.sh`) | Live deploy pending |
| Execution, hidden logs, Retry/Skip/Abort, resume | **Passed** (`test-plan09.sh`) | Live fault-injection pending |
| Final verification, report & manual reboot screen | **Passed** (`test-plan10.sh`) | Live install pending |

## Release-Readiness Checklist

- [x] All 12 roadmap plans (`PLAN-00` through `PLAN-11`) implemented and validated locally.
- [x] `bash -n`, `sh -n`, `shellcheck -S warning`, `git diff --check` clean across all installer modules and tests.
- [x] Zero `/home/chikochi` or `pokemon-colorscripts` references in tracked files.
- [x] Zero real package installations or service mutations performed on the development host.
- [ ] Live VM end-to-end tests on Arch (`systemd`) and Artix (`dinit`, `OpenRC`, `runit`).
- [ ] Owner sign-off on remaining open decisions (`OD-1` through `OD-9`).
