# ADR-006: Install UTM via Homebrew cask; enable utmctl with a one-time TCC grant

- **Status:** Proposed
- **Date:** 2026-06-16

## Context and Problem Statement

Unlike `parallels_automation` (which assumes Parallels is pre-installed),
`utm-automation` owns installing UTM. `utmctl` lives inside `UTM.app`, is an
AppleScript/XPC wrapper that **requires UTM.app to be running**, and triggers a
one-time macOS **Automation (TCC)** permission prompt on first use that cannot
be pre-granted without MDM. We need a repeatable install + enablement step and
a `setup-check` that surfaces these constraints rather than failing opaquely.

## Considered Options

- **A — `brew install --cask utm`.** Installs `UTM.app` to `/Applications` and
  auto-symlinks `utmctl` to `/opt/homebrew/bin/utmctl`.
- **B — Pinned GitHub `.dmg` + SHA-256 verification**, mounted and copied to
  `/Applications`, with a manual `utmctl` symlink.
- **C — Mac App Store version** (paid; auto-updates; feature-identical).

## Decision Outcome

**Chosen option:** A, with **B documented as the reproducible-pin alternative**.

Justification: the Homebrew cask is the lowest-friction path, matches how the
repo installs its other tools, and handles the `utmctl` symlink automatically
(the symlinked path also suppresses the Dock-bounce that calling the in-bundle
binary directly causes). UTM **must be installed to `/Applications`** —
`utmctl` hardcodes that discovery path, so `--appdir` overrides break it. The
macOS Automation grant is made an **explicit one-time interactive step**:
`setup-check` runs `utmctl list` once so the operator can accept the prompt;
subsequent automated runs from the same caller do not re-prompt. Option B is
offered for strict version reproducibility (cask versions are hard to pin);
Option C is fine for a human but adds nothing for automation.

**Liveliness:** UTM (`utmapp/UTM`) — **Active**, 34k+ stars, multi-contributor,
stable v4.7.x + active v5.0 beta line, **Low risk**.

### Consequences

- **Positive:** One command to install; `utmctl` on PATH automatically;
  constraints (TCC, GUI session, `/Applications` requirement) are documented
  and smoke-tested rather than discovered in the field.
- **Negative:** First run needs a human to accept the Automation prompt (no
  fully-unattended bootstrap without MDM PPPC); UTM must be running in a
  logged-in GUI session for any `utmctl` call; cask version pinning is weak.
- **Follow-ups:** `install-utm.sh` + `Makefile.install.mk` (Phase 1). File the
  DMG+SHA reproducible-pin path as a tracked issue. Document the MDM PPPC route
  for fleet pre-granting in `docs/getting-started.md`.
