#!/usr/bin/env bash
# validate.sh — repository validation gate for utm-automation.
#
# Runs security guards (credential / config patterns that must never reach a
# public repo) followed by available linters. Designed to run locally and in
# CI (.github/workflows/validate.yml).
#
# Exit codes:
#   0  PASS — no errors (warnings are informational)
#   1  FAIL — one or more errors
#   2  precondition failure (must run from repo root)
#
# Output follows the fixed-width label convention (OK/SKIP/WARN/INFO/ERROR).
set -euo pipefail

# ── Output helpers (inline: standalone repo, no shared lib) ───────────
ok()    { printf 'OK    [%s] %s\n' "$1" "$2"; }
skip()  { printf 'SKIP  [%s] %s\n' "$1" "$2"; }
warn()  { printf 'WARN  [%s] %s\n' "$1" "$2" >&2; ((WARN_COUNT++)) || true; }
# shellcheck disable=SC2329  # info() is part of the standard helper set; kept for callers added later
info()  { printf 'INFO  %s\n' "$*"; }
err()   { printf 'ERROR [%s] %s\n' "$1" "$2" >&2; ((ERROR_COUNT++)) || true; }

ERROR_COUNT=0
WARN_COUNT=0

cd "$(dirname "$0")" || { echo "ERROR cannot cd to script dir" >&2; exit 2; }
[[ -f VERSION ]] || { echo "ERROR [precondition] run from repo root" >&2; exit 2; }

# Candidate files = what would be committed (tracked + untracked, gitignored
# excluded), so local-only config (.env.local, .gh-expected-identity, .claude/)
# is never scanned. Falls back to find outside a git work tree.
scan_files() {
  if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    git ls-files --cached --others --exclude-standard
  else
    find . -type f -not -path './.git/*' -not -path './.venv/*' \
      -not -path './output-*/*' -not -name '*.iso'
  fi
}

# ── Guard 1: credential material ─────────────────────────────────────
# crypt(3) password hashes, PEM private keys, AWS keys, GitHub tokens.
# shellcheck disable=SC2016  # literal regex; expansion is deliberately not wanted
CRED_PATTERNS='(\$6\$|\$5\$|\$2[aby]\$|passwd[^\n]*crypted|-----BEGIN[ A-Z]*PRIVATE KEY|AKIA[0-9A-Z]{16}|gh[oprsu]_[A-Za-z0-9]{36,}|github_pat_[A-Za-z0-9_]{82,})'
hits=$(scan_files | xargs grep -lEI "${CRED_PATTERNS}" 2>/dev/null | grep -v -e 'validate.sh' -e 'SECURITY.md' || true)
if [[ -n "${hits}" ]]; then
  while IFS= read -r f; do err "credentials" "credential-like pattern in ${f}"; done <<< "${hits}"
else
  ok "credentials" "no crypt hashes / private keys / cloud tokens found"
fi

# ── Guard 2: project-level .claude config must not be tracked ─────────
# (no-mcp-servers policy / CVE-2025-59536 class)
if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  claude_tracked=$(git ls-files '.claude/*' 2>/dev/null || true)
  if [[ -n "${claude_tracked}" ]]; then
    err "claude-config" ".claude/ files are tracked: ${claude_tracked}"
  else
    ok "claude-config" "no .claude/ files tracked"
  fi
else
  skip "claude-config" "not a git work tree"
fi

# ── Guard 3: genericization — no internal org identifiers ────────────
# This repo is public and org-agnostic; internal names must stay out.
naming=$(scan_files | grep -vE 'validate\.sh' | xargs grep -liE 'onesky|psmfd' 2>/dev/null || true)
if [[ -n "${naming}" ]]; then
  while IFS= read -r f; do err "naming" "internal org identifier (onesky/psmfd) in ${f}"; done <<< "${naming}"
else
  ok "naming" "no internal org identifiers present"
fi

# ── Lint: shellcheck ─────────────────────────────────────────────────
if command -v shellcheck >/dev/null 2>&1; then
  mapfile -t sh_files < <(scan_files | grep -E '\.sh$')
  if (( ${#sh_files[@]} > 0 )); then
    if shellcheck "${sh_files[@]}"; then ok "shellcheck" "${#sh_files[@]} script(s) clean"
    else err "shellcheck" "shellcheck reported findings"; fi
  else
    skip "shellcheck" "no shell scripts yet"
  fi
else
  skip "shellcheck" "shellcheck not installed"
fi

# ── Lint: yamllint ───────────────────────────────────────────────────
if command -v yamllint >/dev/null 2>&1; then
  if find . -path ./.git -prune -o \( -name '*.yml' -o -name '*.yaml' \) -print 2>/dev/null | grep -q .; then
    if yamllint . ; then ok "yamllint" "YAML clean"; else err "yamllint" "yamllint reported errors"; fi
  else
    skip "yamllint" "no YAML files yet"
  fi
else
  skip "yamllint" "yamllint not installed"
fi

# ── Lint: markdownlint (optional) ────────────────────────────────────
if command -v markdownlint >/dev/null 2>&1; then
  if markdownlint '**/*.md' --ignore .venv 2>/dev/null; then ok "markdownlint" "Markdown clean"
  else warn "markdownlint" "markdownlint reported findings"; fi
else
  skip "markdownlint" "markdownlint not installed"
fi

# ── Summary ──────────────────────────────────────────────────────────
echo "=================================="
if (( ERROR_COUNT == 0 )); then
  printf 'PASS — %d errors, %d warnings\n' "${ERROR_COUNT}" "${WARN_COUNT}"
  exit 0
else
  printf 'FAIL — %d errors, %d warnings\n' "${ERROR_COUNT}" "${WARN_COUNT}"
  exit 1
fi
