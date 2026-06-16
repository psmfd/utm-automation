# Security Policy

## Reporting a vulnerability

Please report security vulnerabilities **privately** via GitHub's private
vulnerability reporting: open the repository's **Security** tab and click
**Report a vulnerability**. This routes the report to the maintainers through a
private GitHub Security Advisory — do not open a public issue for a security
problem.

We aim to acknowledge a report within a few days and to coordinate disclosure
once a fix is available.

## Scope and threat model

This is automation for **local** UTM virtual machines on macOS Apple Silicon.
It provisions developer VMs over SSH on the operator's own machine. Relevant
security properties:

- **Key-only auth.** VMs are reachable only via an operator-supplied SSH access
  key delivered through a cloud-init seed; the baked account password is locked
  (`passwd -l`). There is no password login path. See `adrs/007-default-user-vmadmin.md`.
- **No secrets in the repo.** This repository must never contain private keys,
  password hashes, tokens, vault files, or any credential material. Public keys,
  usernames, and configuration are the only identity-adjacent content, and the
  naming is intentionally generic (operator-configurable).
- **Supply chain.** The template build uses a community Packer plugin and a
  SHA-pinned Debian cloud image; GitHub Actions are pinned by commit SHA and
  kept current by Dependabot.

## Automated scanning

This repo runs, on every push / pull request:

- GitHub-native **secret scanning + push protection**
- **gitleaks** secret scan (history) with results in the Security tab
- **zizmor** GitHub Actions workflow security audit
- **dependency review** on pull requests + **Dependabot** alerts/updates
- **OpenSSF Scorecard** (scheduled) for supply-chain posture
- `validate.sh` guards (crypt-hash / private-key / `.claude/` config patterns)
  plus `shellcheck`, `yamllint`, `markdownlint`

## Supported versions

Pre-1.0: only the latest tagged release is supported.
