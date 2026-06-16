# Contributing

`utm-automation` follows the same governance as its sibling
[`parallels_automation`](../parallels_automation). This file is the
quick-reference; the design rationale lives in the [v0.1.0 design
plan](docs/plans/v0.1.0-design.md) and the ADRs.

## Branching — GitHub Flow

- **`dev`** is the integration branch. All feature branches PR into `dev`.
- **`main`** is stable; code reaches it only via `dev`→`main` promotion.
- Branch names: `<type>/kebab-description` where `<type>` is a Conventional
  Commits type (`feat/`, `fix/`, `docs/`, `chore/`, `refactor/`, `test/`,
  `ci/`, `style/`). No `release/`, `hotfix/`, or `feature/` prefixes.

## Merge strategy

| PR target | Method | Why |
|-----------|--------|-----|
| `dev` (feature branches) | **Squash and merge** | One commit per feature |
| `main` (promotions from `dev`) | **Create a merge commit** | Preserves shared SHAs |

Do not rebase-merge either target.

## Commits & PR titles — Conventional Commits

`<type>(<scope>): <description>` — imperative, lowercase, no trailing period.
No authorship attributions. Breaking changes use `!` after type/scope. The PR
title becomes the squash commit message on `dev`.

## Versioning — SemVer (pre-1.0)

The `VERSION` file is canonical. Pre-1.0, **breaking changes bump MINOR**
(SemVer §4); features bump MINOR; fixes bump PATCH. Tags `vX.Y.Z` are cut from
`main` only. Release automation is deferred (as in the sibling).

## ADRs

Any new/changed/removed convention or architectural decision gets an ADR in
`adrs/` using `adrs/TEMPLATE.md` (MADR minimal). Sequential, zero-padded,
never reused. Supersede — do not edit — a prior decision. The backend
decisions are ADR-002…008 (D1–D7); read them before changing the build,
lifecycle, auth, inventory, or template model.

## Plan before code

Substantive implementation follows the per-phase plan in
[`docs/plans/v0.1.0-design.md`](docs/plans/v0.1.0-design.md). Each phase is one
PR with its own per-task review gate (linter + tests/validation where they
exist). Trivial single-line/doc-only edits are exempt.

## Validation (once CI lands in Phase 0)

`validate.sh` / CI will run `shellcheck`, `markdownlint`, `yamllint`,
`ansible-lint`, and `packer validate -syntax-only` on every PR to `dev`/`main`.
