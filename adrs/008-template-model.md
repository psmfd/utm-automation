# ADR-008: Template model — golden stopped VM, no template plane

- **Status:** Proposed
- **Date:** 2026-06-16

## Context and Problem Statement

Parallels has a first-class **template plane**: `prlctl set --template on`
moves a VM out of the regular listing (`prlctl list -a`) into a templates-only
plane (`prlctl list -a -t`), and clones track their source. UTM has **none of
this**: there is no template flag, no `utmctl create` (VMs are only created via
the GUI, AppleScript, or by copying a `.utm` bundle), and no parent/clone
provenance metadata. The sibling's template scripts (`template-create.sh`,
`template-delete.sh`, `template-list.sh`, `lib.sh:vm_list_all_names` two-plane
query, `delete_template`) all assume the Parallels model.

## Considered Options

- **A — "Golden stopped VM" convention.** The Packer output `.utm` bundle is
  the template, kept **stopped** and identified solely by the `tmpl-*` name
  prefix. One `utmctl list` enumerates everything; `template-*` scripts become
  bundle management (clone / `cp -r` / `utmctl delete`).
- **B — Emulate a template plane** by relocating template bundles to a
  separate directory UTM does not scan, registering on demand.
- **C — Keep templates outside UTM** as archived qcow2/bundle tarballs,
  importing per build.

## Decision Outcome

**Chosen option:** A.

Justification: A is the smallest deviation from the sibling's user-visible
behavior (`tmpl-debian-2.0`, auto-increment naming, `make template-*` targets
all survive) while matching UTM's actual capabilities. `vm_list_all_names`
collapses its two `prlctl` calls into a single `utmctl list`. The clone-source
provenance check in `template-delete` has no UTM equivalent, so it is replaced
with a `tmpl-*`/`<prefix>-NN` name-prefix heuristic plus a warning — a
best-effort guard, not the exact dependency check Parallels provided. B and C
add a registration/import layer for a fleet size (1–10 VMs) that does not need
it.

### Consequences

- **Positive:** `make template-build/list/delete` and the naming conventions
  port; single-call listing is simpler than the two-plane query.
- **Negative:** A "template" is an ordinary stopped VM — nothing prevents
  starting it by mistake; the dependent-clone check is heuristic, not exact;
  hardware reconfig (`prlctl set --cpus/--memsize`) has no `utmctl` equivalent
  and must be done at build time (Packer) or via `PlistBuddy`.
- **Follow-ups:** `template-*.sh` rework (Phase 3). Document the "do not start
  the template" convention in `docs/maintaining.md`.
