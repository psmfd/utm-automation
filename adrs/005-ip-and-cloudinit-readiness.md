# ADR-005: IP discovery via guest agent; cloud-init readiness via SSH poll

- **Status:** Proposed
- **Date:** 2026-06-16

## Context and Problem Statement

`parallels_automation` resolves a clone's IP with `prlctl list -o ip` (via
Parallels Tools) and waits for first-boot completion with `prlctl exec <vm>
cloud-init status` — an out-of-band channel that is always available on
Parallels. UTM has neither: `utmctl ip-address` and `utmctl exec` both require
`qemu-guest-agent` in the guest, and `utmctl exec` is unreliable before the
guest agent is fully up. We need IP discovery and a cloud-init-done signal
that work on the UTM/QEMU backend.

## Considered Options

- **For IP:** (A1) `utmctl ip-address` with guest-agent baked into the
  template; (A2) ARP-scan of the shared-network subnet.
- **For readiness:** (B1) `utmctl exec … cloud-init status`; (B2) **SSH poll**
  of `cloud-init status`; (B3) poll until SSH simply succeeds.

## Decision Outcome

**Chosen:** **A1** (guest-agent IP) + **B2** (SSH poll for cloud-init).

Justification: A1 is the closest analogue to the sibling and gives a real
interface address rather than a heuristic ARP guess; it is reliable once
`qemu-guest-agent` is in the template (ADR-003 installs it). B2 works because
cloud-init applies `ssh_authorized_keys` **before** `runcmd` — so the access
key is present, and SSH is reachable, before the sshd-hardening step finishes.
Polling `cloud-init status` over SSH gives an authoritative `done`/`error`
signal (B3's "SSH works" is weaker — it can succeed mid-provision). B1 is kept
only as a documented fallback if SSH is somehow unavailable, since it shares
A1's guest-agent dependency anyway.

### Consequences

- **Positive:** `vm_wait_for_ip` and `vm_wait_for_cloud_init` keep their
  polling/timeout structure from `lib.sh`; only the inner command changes.
- **Negative:** Hard dependency on `qemu-guest-agent` in the template — if it
  is missing, `utmctl ip-address` returns nothing and the inventory silently
  yields zero hosts (Risk R3). The SSH poll requires the access key already
  seeded (true by construction via ADR-004).
- **Follow-ups:** Template smoke test asserts guest-agent presence (ADR-003).
  `vm_wait_for_cloud_init` SSH poll reuses the `~/.ssh/utm_vm` access key
  and `StrictHostKeyChecking=accept-new`.
