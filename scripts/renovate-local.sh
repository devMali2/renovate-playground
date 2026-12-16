#!/usr/bin/env bash
# Run open-source Renovate from your Mac.
#
#   ./scripts/renovate-local.sh local                 # scan this folder only, no GitHub, nothing created
#   ./scripts/renovate-local.sh dry-run  owner/repo   # read GitHub repo, show what would happen, create nothing
#   ./scripts/renovate-local.sh run      owner/repo   # real run: creates branches, PRs, Dependency Dashboard
#
# For dry-run / run, export RENOVATE_TOKEN first (never commit it).
set -euo pipefail

RENOVATE_VERSION="${RENOVATE_VERSION:-45.38.0}"
MODE="${1:-}"
REPO="${2:-}"
LOG_LEVEL="${LOG_LEVEL:-info}"
# Renovate needs Node >=24.22.3; npx fetches a suitable Node so your local version does not matter.
renovate() { npx --yes -p node@24 -p "renovate@${RENOVATE_VERSION}" renovate "$@"; }

case "$MODE" in
  local)
    cd "$(dirname "$0")/.."
    LOG_LEVEL="$LOG_LEVEL" renovate --platform=local --dry-run=lookup \
      --report-type=file --report-path=renovate-report.json
    echo "Report written to renovate-report.json"
    ;;
  dry-run|run)
    [[ -z "$REPO" ]] && { echo "Usage: $0 $MODE <owner/repo>"; exit 1; }
    [[ -z "${RENOVATE_TOKEN:-}" ]] && { echo "Set RENOVATE_TOKEN first: export RENOVATE_TOKEN=<token>"; exit 1; }
    ARGS=(--platform=github --onboarding=false --require-config=required)
    [[ "$MODE" == "dry-run" ]] && ARGS+=(--dry-run=full)
    LOG_LEVEL="$LOG_LEVEL" renovate "${ARGS[@]}" "$REPO"
    ;;
  *)
    sed -n '2,9p' "$0"; exit 1
    ;;
esac
