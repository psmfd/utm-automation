# ADR-003: Build templates with the utm/cloud builder over a Debian genericcloud image

- **Status:** Proposed
- **Date:** 2026-06-16

## Context and Problem Statement

`parallels_automation` builds templates with Packer's first-party
`parallels-iso` builder doing an unattended preseed netinst. UTM has **no
official Packer plugin**, and the ARM64 UEFI ISO-boot path under QEMU is
fragile (`packer-plugin-qemu` issue #145, open since 2023). We need a
reproducible way to produce a Debian 13 ARM64 template that UTM can boot and
clone, reusing as much of the existing Packer investment (shell + ansible
provisioners) as possible.

## Considered Options

- **A — `packer-plugin-utm` `utm/cloud` builder + Debian `genericcloud`
  qcow2.** Community plugin (`naveenrajm7/packer-plugin-utm`) imports a
  cloud-init-ready qcow2 and assembles the `.utm` bundle; our provisioners run
  on top.
- **B — Packer `qemu`/HVF builder → hand-authored `.utm` bundle** via
  `PlistBuddy`. No plugin dependency, no UTM GUI session needed, but manual
  bundle plumbing + UEFI-NVRAM re-init.
- **C — Port the preseed netinst** to `utm/iso` or raw `packer-plugin-qemu`.

## Decision Outcome

**Chosen option:** A, with **B as the documented fallback**.

Justification: starting from the official `debian-13-genericcloud-arm64.qcow2`
(SHA-pinned, cloud-init preinstalled, Debian Cloud Team maintained) is faster
(~1–3 min vs 10–30+), more reproducible, and sidesteps the ARM64 ISO-boot
fragility entirely. Only the Packer *source* block changes — the shell and
`ansible` provisioners (install `qemu-guest-agent`, pin NoCloud, set the
`vmadmin` default user per ADR-007, clean for templating) are reused.
Option C keeps the least and breaks the most. Option B is the insurance path
if the plugin dependency becomes untenable.

**Liveliness (per the dependency-evaluation rule):** `naveenrajm7/packer-plugin-utm`
— **Active**, last release v4.0.0 (Nov 2025), single primary maintainer,
**Medium risk**. `hashicorp/packer-plugin-qemu` (used by fallback B) —
**Maintenance-only/Stale**, last release v1.1.4 (Jul 2024), ARM64/macOS issues
unaddressed, **Medium risk**. QEMU and cloud-init are **Active / Low risk**.

### Consequences

- **Positive:** Fast, reproducible, SHA-verifiable builds; provisioners reused
  unchanged; avoids the ISO-boot bug class.
- **Negative:** Adds a single-maintainer plugin to the toolchain; the
  `utm/cloud` builder requires UTM running in a GUI macOS session (no headless
  CI build); genericcloud's fixed disk layout (no LVM) is accepted.
- **Follow-ups:** File the hand-authored-bundle fallback (Option B) as a
  tracked issue. Template smoke test must assert `qemu-guest-agent` is
  installed and `utmctl ip-address` returns IPv4 before declaring success.
