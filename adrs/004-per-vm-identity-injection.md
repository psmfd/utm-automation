# ADR-004: Inject per-VM identity by attaching the NoCloud seed ISO via AppleScript

- **Status:** Proposed
- **Date:** 2026-06-16

## Context and Problem Statement

`parallels_automation` gives each clone its identity (hostname, SSH access
key, sshd hardening) by attaching a cloud-init NoCloud seed ISO with `prlctl
set --device-add cdrom --image X --connect`, then ejecting it after first
boot. **UTM exposes no `utmctl` verb to attach or eject a CD-ROM/ISO** to a
VM. We need an equivalent mechanism that preserves the seed-ISO content
(unchanged) and the clone → inject → boot → detach flow.

## Considered Options

- **A — AppleScript drive update.** Template ships a pre-defined `cidata`
  removable drive; after `utmctl clone`, a small `osascript` helper
  (`lib/utm-attach.sh`) points that drive at the per-VM seed ISO via `update
  configuration of vm … with {drives: …}`, then detaches after boot.
- **B — Edit `config.plist` with `PlistBuddy`** while UTM is quit: add/modify
  the CD `Drive` entry referencing the ISO in `Data/`, relaunch UTM.
- **C — VirtioFS host-shared directory** carrying the NoCloud data instead of
  an ISO; rebuild the template's cloud-init datasource to read from it.
- **D — `-cdrom` QEMU extra-args** baked per-VM.

## Decision Outcome

**Chosen option:** A, with **B as the documented fallback**.

Justification: A keeps the seed-ISO content and the overall lifecycle
identical to the sibling — only the attach/detach calls change from `prlctl`
to `osascript`. It is the path UTM officially documents for scripting drive
changes. B is more robust to AppleScript quirks but requires quitting UTM
(disruptive) and is sensitive to `config.plist` format drift across UTM
versions — so it is the fallback, not the default. C is the most reliable
long-term but requires rebuilding the template's datasource and abandoning the
ISO model (larger blast radius than warranted now). D bypasses UTM's drive
management and is brittle.

### Consequences

- **Positive:** Seed content and `vm-create` flow port nearly verbatim; no UTM
  restart in the happy path.
- **Negative:** Depends on UTM's AppleScript dictionary remaining stable;
  attach is slower and less atomic than a native CLI verb; the template must
  carry a pre-defined removable drive slot.
- **Follow-ups:** `lib/utm-attach.sh` (new). Pin a tested UTM version. Document
  the PlistBuddy fallback in `docs/maintaining.md`. Detach uses the
  `with_timeout` wrapper (carried from `lib.sh`) to defend against a blocked
  guest-agent eject, mirroring the sibling's `#19` defense.
