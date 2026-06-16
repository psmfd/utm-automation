# ADR-007: Keep vmadmin as the default user on a genericcloud base

- **Status:** Proposed
- **Date:** 2026-06-16

## Context and Problem Statement

The Ansible roles and playbooks carried over from `parallels_automation`
hard-code the user `vmadmin` (sudo group membership, home paths,
`become_user`). The Parallels template baked that user via preseed. The chosen
UTM build base — the Debian `genericcloud` qcow2 (ADR-003) — instead ships
`debian` as the cloud-init default user. If left unaddressed, the seed's
top-level `ssh_authorized_keys` would land in `~debian` and every
`vmadmin`-keyed role would break.

## Considered Options

- **A — Provisioner sets `vmadmin` as cloud-init default_user** at template
  build time (`/etc/cloud/cloud.cfg.d/99_utm.cfg`, mirroring the sibling's
  `99_parallels.cfg`), with a cloud-init `users:` block in the seed as backup.
- **B — Adopt `debian` as the user** and rewrite every role + the SSH config.
- **C — Rename the default user post-boot** via a cloud-init `runcmd`.

## Decision Outcome

**Chosen option:** A.

Justification: A preserves the sibling's user contract exactly, so the Ansible
tree ports unchanged (its single biggest reuse win). The provisioner writes
`system_info.default_user.name: vmadmin` (plus `lock_passwd: true`, the
load-bearing setting from Parallels ADR-004 that keeps the account key-only
across clones) so the seed's `ssh_authorized_keys` shorthand routes to the
right home. The seed also carries an explicit `users:` block as defense in
depth. B is a large, pointless rewrite; C is racy and fragile. While editing
the seed, also fix the latent Debian-13 issue carried from the sibling:
`runcmd` `systemctl reload ssh` → `reload-or-restart ssh.service`
(Debian 13 uses socket-activated `ssh.socket`).

### Consequences

- **Positive:** Ansible roles/playbooks port with zero user-related changes;
  auth posture (key-only, locked password) matches the sibling.
- **Negative:** Couples the template build to a cloud-init drop-in file; the
  `genericcloud` default `debian` user remains present (harmless, unused).
- **Follow-ups:** Template smoke test asserts `id vmadmin` succeeds and the
  account is password-locked (`passwd -S vmadmin` → `L`). Carries
  ADR-002/ADR-004's `lock_passwd: true` coordination note from the sibling.
