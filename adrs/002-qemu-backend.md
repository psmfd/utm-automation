# ADR-002: Use the QEMU backend, not Apple Virtualization

- **Status:** Proposed
- **Date:** 2026-06-16

## Context and Problem Statement

UTM can run a Linux guest under two backends: the **QEMU** emulator/hypervisor
or Apple's **Virtualization framework** (Apple VZ). The automation depends on
three guest-integration capabilities — IP discovery (`utmctl ip-address`),
out-of-band exec (`utmctl exec`), and attaching a cloud-init NoCloud seed
CD-ROM. The backend choice determines whether those capabilities exist at all.

## Considered Options

- **A — QEMU backend.** Full QEMU device model: virtio-serial (→
  `qemu-guest-agent`), removable CD-ROM (→ NoCloud seed), emulated networking.
  ~5–15% slower than native on Apple Silicon.
- **B — Apple Virtualization backend.** Near-native speed via
  Hypervisor.framework, but `utmctl ip-address`/`exec` return "operation not
  supported by the backend" (`-2700`), and there is no cloud-init seed-CD path
  (would force `ds=nocloud-net` over a local HTTP server + ARP-scan IP
  discovery).

## Decision Outcome

**Chosen option:** A — QEMU.

Justification: QEMU is the only backend on which the `parallels_automation`
reuse model holds. `qemu-guest-agent` over the auto-wired
`org.qemu.guest_agent.0` virtio-serial channel gives `utmctl ip-address`
(replacing `prlctl list -o ip`) and the removable CD-ROM gives the NoCloud
seed path (replacing `prlctl set --device-add cdrom`). The performance cost is
immaterial for dev VMs. Apple VZ would require re-architecting IP discovery and
cloud-init delivery for a speed gain we do not need.

### Consequences

- **Positive:** Guest-agent IP/exec and seed-CD attach are available; the
  inventory and seed mechanisms port from the sibling with minimal change.
- **Negative:** ~5–15% guest CPU overhead vs Apple VZ; the template is
  QEMU-specific and not portable to an Apple-VZ-only configuration.
- **Follow-ups:** D1 prerequisite for ADR-004 (seed attach) and ADR-005
  (IP/readiness). The template build (ADR-003) must install `qemu-guest-agent`.
