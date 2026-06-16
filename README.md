# UTM Automation

Automate **UTM** VM lifecycle on macOS Apple Silicon — installing UTM,
building a Debian 13 ARM64 template, deploying per-VM clones, and
post-provisioning them with Ansible over SSH. Sibling of
[`parallels_automation`](../parallels_automation), which does the same for
Parallels Desktop.

## Status

- **Phase:** Planning / bootstrap. `v0.1.0` (pre-1.0; breaking changes bump
  MINOR per SemVer §4).
- **Authoritative deliverable:** the [v0.1.0 Design & Implementation
  Plan](docs/plans/v0.1.0-design.md). Read it first.
- **Decisions:** backend = **QEMU** ([ADR-002](adrs/002-qemu-backend.md));
  build = **`utm/cloud` + Debian genericcloud qcow2**
  ([ADR-003](adrs/003-utm-cloud-build-pipeline.md)). See `adrs/` for the full
  D1–D7 set (ADR-002…008).
- **Implementation:** not yet started. The Makefile, scripts, Packer config,
  and Ansible tree land in the phased PRs described in the design plan.

## Why a separate repo

UTM diverges from Parallels in five ways that reshape the backend (no Packer
plugin, no CLI ISO-attach, guest-agent-dependent IP/exec, a one-time macOS
Automation grant, and no template plane). The Ansible layer, cloud-init model,
key-only auth, naming, and `~/.ssh/config` automation all carry over unchanged;
only the build + lifecycle layer is re-platformed. The full gap analysis is in
[§3 of the design plan](docs/plans/v0.1.0-design.md#3-the-core-finding--where-utm-diverges).

## Target workflow (once implemented)

```bash
make install-utm                              # brew cask UTM + utmctl + one-time TCC grant
make setup-check                              # verify utmctl/packer/pdm/shellcheck
make template-build                           # → tmpl-debian-2.0 (.utm, stopped)
make vm-create TEMPLATE=tmpl-debian-2.0       # clone + seed ISO + ssh-config → dev-local-01
ssh dev-local-01
make dev-provision NAME=dev-local-01          # full dev stack via Ansible
```

## Documentation

| Doc | Description |
| --- | --- |
| [v0.1.0 Design & Implementation Plan](docs/plans/v0.1.0-design.md) | The plan: gap analysis, D1–D7 decisions, phases, risks, efficacy report |
| [ADRs](adrs/) | Architecture decisions (MADR minimal) — ADR-001 governance, ADR-002…008 = D1–D7 |
| [CONTRIBUTING](CONTRIBUTING.md) | GitHub Flow, Conventional Commits, versioning |
| [CLAUDE.md](CLAUDE.md) | Guidance for Claude Code in this repo |

## License

Released under the [MIT License](LICENSE).
