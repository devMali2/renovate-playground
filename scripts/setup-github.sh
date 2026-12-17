#!/usr/bin/env bash
# One-time setup of the playground repo in YOUR OWN GitHub account.
#
#   ./scripts/setup-github.sh [repo-name]     (default: renovate-playground)
#
# What it does (all via the GitHub CLI, using the account `gh auth status` shows):
#   1. git init + first commit, create a PUBLIC repo, push main
#   2. enable Dependabot *alerts* (Renovate reads them for security PRs; Dependabot *updates* stay off)
#   3. create labels used by renovate.json
#   4. create environments: development (no gate) and production (you must approve)
#   5. protect main: PR required + the CI "validate" check must pass; allow auto-merge
#   6. ask you to paste RENOVATE_TOKEN into the repo secret (input is hidden, never written to disk)
set -euo pipefail
cd "$(dirname "$0")/.."

NAME="${1:-renovate-playground}"
OWNER="$(gh api user --jq .login)"
REPO="$OWNER/$NAME"
USER_ID="$(gh api user --jq .id)"
echo "==> Target repo: $REPO (public)"
read -r -p "Continue? [y/N] " ok; [[ "$ok" == "y" ]] || exit 1

echo "==> 1. Create repo and push"
if [[ ! -d .git ]]; then
  git init -b main
  git add -A
  git commit -m "Initial playground for Renovate evaluation"
fi
gh repo create "$REPO" --public --source . --remote origin --push \
  --description "Playground for evaluating Renovate dependency automation"

echo "==> 2. Enable Dependabot alerts (alerts only)"
gh api -X PUT "repos/$REPO/vulnerability-alerts" >/dev/null

echo "==> 3. Labels"
for l in "dependencies:0366d6" "major:d93f0b" "security:b60205" "ci:5319e7"; do
  gh label create "${l%%:*}" --color "${l##*:}" --repo "$REPO" --force >/dev/null
done

echo "==> 4. Environments"
gh api -X PUT "repos/$REPO/environments/development" >/dev/null
gh api -X PUT "repos/$REPO/environments/production" --input - >/dev/null <<JSON
{ "reviewers": [ { "type": "User", "id": $USER_ID } ], "prevent_self_review": false }
JSON

echo "==> 5. Branch protection on main"
gh api -X PUT "repos/$REPO/branches/main/protection" --input - >/dev/null <<'JSON'
{
  "required_status_checks": { "strict": false, "contexts": ["validate"] },
  "enforce_admins": true,
  "required_pull_request_reviews": { "required_approving_review_count": 0 },
  "restrictions": null
}
JSON

# Lets GitHub merge minor/patch PRs by itself once "validate" passes
gh repo edit "$REPO" --enable-auto-merge

echo "==> 6. RENOVATE_TOKEN secret"
echo "Create a token first (see README, 'Create the token'). Paste it below; input is hidden."
gh secret set RENOVATE_TOKEN --repo "$REPO"

echo
echo "Done. Next:"
echo "  - Actions tab -> 'Renovate' -> Run workflow (dryRun=full first, then false)"
echo "  - or locally: export RENOVATE_TOKEN=...; ./scripts/renovate-local.sh run $REPO"
echo "  - Repo: https://github.com/$REPO"
