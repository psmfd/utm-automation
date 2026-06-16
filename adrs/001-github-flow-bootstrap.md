# ADR-001: GitHub Flow bootstrap & governance baseline

- **Status:** Accepted
- **Date:** 2026-06-16

## Context and Problem Statement

`utm-automation` is a greenfield sibling of the mature `parallels_automation`
repo. Before any backend code is written we need a governance baseline:
branching model, commit conventions, versioning, ADR discipline, and lint/CI
gates. Inventing a new model would diverge needlessly from the proven sibling
and fragment the operator's muscle memory across two near-identical repos.

## Considered Options

- **A — Mirror `parallels_automation`'s governance** (GitHub Flow with `dev`
  integration branch, Conventional Commits, MADR ADRs, SemVer pre-1.0,
  `validate.sh` lint gate).
- **B — Adopt trunk-based development** with direct commits to `main`.
- **C — Defer governance** until the code stabilizes.

## Decision Outcome

**Chosen option:** A.

Justification: the sibling repo's governance is already validated against this
exact problem shape (macOS VM automation, Bash + Packer + Ansible, solo
maintainer). Mirroring it gives zero-friction context transfer and lets the
two repos share rules verbatim. `dev` is the integration branch; feature
branches `<type>/kebab-desc` PR into `dev` (squash), `dev`→`main` promotes via
merge commit, tags `vX.Y.Z` on `main` only. Pre-1.0, breaking changes bump
MINOR (SemVer §4). Every convention/architecture change gets an ADR.

### Consequences

- **Positive:** Identical workflow to `parallels_automation`; rules and CI
  config are copy-portable; reviewers need no re-onboarding.
- **Negative:** Inherits the sibling's conventions wholesale, including any
  that may not yet be load-bearing here (e.g. release automation deferred).
- **Follow-ups:** Phase 0 lands the Makefile thin-loader, lint configs,
  `validate.yml` CI, `CONTRIBUTING.md`, and `CLAUDE.md`. Release automation
  (`semantic-release`) is deferred, as in the sibling.
