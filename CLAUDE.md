# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with
code in this repository.

## What this is

Automates the full **UTM** VM lifecycle on **macOS Apple Silicon (ARM64)
only** — installing UTM, building Debian 13 ARM64 templates, deploying VMs
from them, and provisioning them with Ansible. Sibling of
`../parallels_automation` (the proven baseline this mirrors). All VM
operations go through `utmctl` plus a thin AppleScript helper — never the GUI
by hand.

The pipeline is: **Make target → Packer (`utm/cloud` builder, template build)
or Bash script (VM lifecycle via `utmctl`) → UTM/QEMU → VM → Ansible over SSH
(post-provision)**.

## Current state

**Planning / bootstrap phase.** The authoritative artifact is
[`docs/plans/v0.1.0-design.md`](docs/plans/v0.1.0-design.md). The backend
design decisions are recorded as `adrs/002`–`adrs/008` (D1–D7). The Makefile,
`.config/` scripts, Packer config, and `ansible/` tree are **not yet written**
— they land in the phased PRs described in the design plan. Do not assume those
paths exist yet; consult the plan for the intended layout before creating them.

## Architecture you can't see from one file (intended, per the plan)

- **Makefile is a thin loader** (mirrors the sibling): the root `Makefile`
  defines only `help` and auto-includes every `.config/Makefile.*.mk`. New
  feature areas add a new `.mk`; every committed target carries a `##
  description` comment for `make help`.
- **`lib.sh` is the shared backbone**: logging, `with_timeout` (macOS has no
  `timeout(1)`), naming/auto-increment math, IP/cloud-init polling, and the
  `~/.ssh/config` sentinel-block manager. Most of it ports from the sibling
  unchanged; the `prlctl`-touching helpers become `utmctl` (see ADR-002…008).
- **UTM ≠ Parallels.** Five gaps drive the backend design — no Packer plugin
  (community `utm/cloud` builder instead), no CLI ISO-attach (AppleScript /
  PlistBuddy instead — ADR-004), guest-agent-dependent IP/exec (ADR-005),
  one-time macOS Automation (TCC) grant + UTM-must-be-running (ADR-006), and no
  template plane (golden stopped VM — ADR-008). Read `docs/plans/v0.1.0-design.md`
  §3 before touching the backend.

## Conventions

- **Bash:** `set -euo pipefail`; target Bash 5.x (Homebrew), not macOS
  `/bin/bash` 3.x; new scripts source `lib.sh` and support `--help`; must pass
  `shellcheck`.
- **Ansible:** managed via PDM; FQCNs; passes `ansible-lint` production
  profile; guests are Debian 13 ARM64 (`apt`, systemd, `nftables`; socket-
  activated `ssh.socket`).
- **Git:** GitHub Flow — branch off `dev`, PR to `dev` (squash), promote
  `dev`→`main` via merge commit, tag `vX.Y.Z` on `main` only. Conventional
  Commits, no authorship trailers. Pre-1.0 breaking changes bump MINOR.
- **ADRs:** any new/changed convention or architectural decision goes in
  `adrs/` (MADR minimal, `adrs/TEMPLATE.md`), sequential zero-padded numbering,
  never reused; supersede rather than edit.
- **Plan before code:** the design plan is the approved blueprint; substantive
  implementation still follows the plan-before-code rule per phase.
