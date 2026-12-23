# Nuroneko Installer — Architecture & Data Model (PLAN-01)

This specification defines the modular Bash architecture and pure-Bash data contracts shared by all four Nuroneko installation profiles (`minimal`, `recommended`, `full`, `custom`).

## 1. Design Constraints

- **Zero heavy runtimes:** Pure Bash (`>= 4.4`) + standard POSIX/coreutils (`awk`, `grep`, `sort`, `mktemp`, `mv`). No mandatory `jq`, Python, or Node dependency for minimal TTY operation.
- **One engine, four profiles:** Profile differences live purely in declarative data manifests.
- **Non-root user config:** Elevated privileges (`sudo`/`doas`) are isolated to package installation, `/etc` & `/usr` system setup, and init service management.
- **Read-only detection:** System detection (`PLAN-02`) never installs packages or modifies services.

## 2. Module Boundaries & Responsibilities

| Layer | Location | Responsibility |
| :--- | :--- | :--- |
| Orchestrator | `install.sh` | 10-step flow, CLI flags (`--dry-run`, `--symlink`, `doctor`), traps |
| Data Model | `scripts/install/schemas.sh` | Exit codes, snapshot, plan TSV, and atomic journal helpers |
| UI / Fallback | `scripts/install/ui.sh` *(PLAN-03)* | Gum TUI wrappers + 80×24 basic CLI fallback |
| Detection | `scripts/install/detect-system.sh` *(PLAN-02)* | Read-only system probes & conflict/blocker classification |
| Init Adapters | `scripts/init/{detect,common,systemd,dinit,openrc,runit}.sh` | Service queries, enable, disable across 4 init systems |
| Profiles | `profiles/` *(PLAN-05)* | Declarative manifests & Custom selection state |
| Catalog | `packages/catalog/` *(PLAN-06)* | Structured app/package metadata & risk notices |
| Resolver | `scripts/install/resolve.sh` *(PLAN-07)* | Dependency expansion, conflicts, gaming readiness, plan output |
| Deployment | `scripts/install/{backup,deploy-configs,deploy-assets,services}.sh` *(PLAN-08)* | Allowlist backup/deploy, ownership, SDDM migration |
| Execution | `scripts/install/execute.sh` *(PLAN-09)* | Hidden logs, Retry/Skip/Abort, state-verified resume |
| Verification | `scripts/install/validate.sh`, `doctor.sh` *(PLAN-10)* | Post-install checks, report, manual reboot guidance |

## 3. Ten-Step State Machine

1. `welcome` — Menu (`Start`, `System Info`, `Docs`, `Exit`), Gum bootstrap
2. `detect` — Read-only system snapshot; blocks on `blocker`
3. `profile` — Choose `minimal` | `recommended` | `full` | `custom`
4. `configure` — Custom only (Browser, Offline Music, Online Music, Additional Apps)
5. `resolve` — Expand deps, detect conflicts, emit deterministic plan TSV
6. `review` — Show grouped summary, warnings, and consent gates
7. `confirm` — Explicit user approval (refused if blockers/unapproved consents exist)
8. `execute` — Run atomic steps with journal, hidden logs, Retry/Skip/Abort
9. `verify` — Check packages, services, DM exclusivity, files, ownership
10. `complete` — Status (`complete` | `complete_with_warnings` | `incomplete`), manual reboot hint

## 4. Data Contracts (`scripts/install/schemas.sh`)

- **Exit codes:** `0` OK, `1` Error, `2` Usage, `10` Hard blocker, `11` Unapproved conflict, `130` Cancelled (`Ctrl+C`).
- **System Snapshot:** sorted `KEY=VALUE` fields followed by `CHECK\t<level>\t<id>\t<message>\t<remediation>` where `<level>` is `ok | warning | conflict | blocker`.
- **Installation Plan:** TSV header `ORDER\tAPP_ID\tSOURCE\tPACKAGE\tACTION\tCRITICALITY\tNOTE`.
- **Journal:** Atomic temp-file + `mv` at `${XDG_STATE_HOME:-$HOME/.local/state}/nuroneko/install-journal.tsv` (`STEP_ID\tSTATUS\tISO8601_UTC\tDETAIL`). Resume must re-verify actual system state.

## 5. Propagation Rules

- `DRY_RUN=true` must bypass every filesystem, package, and service mutation across all layers.
- `DEPLOY_MODE=copy|symlink` flows from `install.sh` into deployment and backup modules.
