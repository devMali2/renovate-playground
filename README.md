# Renovate Playground

A small practice service for testing **open-source, self-hosted Renovate** on a personal GitHub account before using it on the organization's repos.

Its dependencies are **deliberately out of date**, so Renovate has updates to propose:
- `lodash 4.17.20` has a known vulnerability, which should produce a security PR.
- `express 4.18.2` and `dotenv 16.0.3` have both minor and major updates available.
- The dev tools (eslint 8, jest 29, typescript 5.4, …) have several major updates available.

The steps below follow the three points agreed with your manager.

| Manager's point | Where it is covered |
|---|---|
| 1. See how Renovate works on your own repo | Steps 1–6 |
| 2. Check whether GitHub CI/CD can replace manual steps | Steps 7–8 |
| 3. If a dashboard is needed, check its permissions and security | Step 9 and [docs/FINDINGS.md](docs/FINDINGS.md) |

## Files

| File | Purpose |
|---|---|
| `renovate.json` | Update policy: minor and patch updates are grouped and merge automatically once `validate` passes; majors get a PR that a person merges; workflow-file updates need approval on the dashboard; skips releases newer than 3 days |
| `.github/workflows/ci.yml` | Checks on every PR: install, lint, typecheck, test, build and audit. The required check is called `validate`. |
| `.github/workflows/renovate.yml` | Runs Renovate in GitHub Actions after every merge to `main`, at :17 and :47 past each hour (GitHub may start it late), or on demand |
| `.github/workflows/deploy-dev.yml` | Merging to `main` triggers a simulated dev deploy, followed by a real API health check |
| `.github/workflows/release-prod.yml` | Started by hand. Runs checks, then waits for your approval, then a simulated production deploy. |
| `scripts/renovate-local.sh` | Runs Renovate from your Mac (local scan, dry run or real run) |
| `scripts/setup-github.sh` | One-time setup: creates the repo, branch protection, environments and secret |

---

## Point 1: How Renovate works

### Step 1. Scan locally (no GitHub, no token)
```bash
npm install
./scripts/renovate-local.sh local     # writes renovate-report.json
```
This lists every update Renovate would propose. Nothing is created anywhere.

### Step 2. Create the token
Go to GitHub → Settings → Developer settings → Personal access tokens.

- **Fine-grained token (try this first):** give it access to the playground repo only, with these permissions:
  - Contents: read and write
  - Pull requests: read and write
  - Issues: read and write (for the Dependency Dashboard)
  - Commit statuses: read and write (Renovate posts a `renovate/stability-days` pass or pending status for the `minimumReleaseAge` rule; without it, runs abort with "Repository has changed during renovation")
  - Workflows: read and write (only needed if you approve updates to GitHub Actions versions)
  - Dependabot alerts: read
  - Metadata: read
- **Classic token (if the fine-grained one fails):** scopes `repo` and `workflow`.

Write down which permissions you actually needed. This goes into the findings for Point 3.

### Step 3. Create the GitHub repo
```bash
./scripts/setup-github.sh             # asks for confirmation, then asks you to paste the token
```
After this, `main` is protected: every change needs a PR, the `validate` check must pass, and this applies to you as well.

### Step 4. First Renovate run
Run it either way:
- **GitHub Actions:** Actions → *Renovate* → *Run workflow*. Use `dryRun = full` first, then `false`.
- **From your Mac:**
  ```bash
  export RENOVATE_TOKEN=<token>
  ./scripts/renovate-local.sh dry-run <you>/renovate-playground   # preview only
  ./scripts/renovate-local.sh run     <you>/renovate-playground   # creates PRs and the dashboard
  ```

What to expect:
- A **"Dependency Dashboard"** issue.
- One grouped PR, **"Update non-major dependencies"**.
- A security PR for lodash, labelled `security`.
- A separate PR for each major update. A person reviews and merges these.
- GitHub Actions version updates are **not** created. They wait on the dashboard for approval.

### Step 5. Review the PR workflow
For each PR, check:
- the description (release notes and changelogs),
- that CI runs on it,
- who merges it: minor and patch PRs merge themselves when `validate` passes; majors wait for you.

Then try each of these:
- **Merge one PR, then run Renovate again.** The remaining PRs get rebased.
- **Tick "rebase" in a PR's description, then run Renovate again.**
- **Close a PR without merging.** Renovate ignores that version from then on.
- **Break a test on a Renovate branch.** CI fails, branch protection blocks the merge, and the deploy never runs.

### Step 6. Use the Dependency Dashboard
Open the *Dependency Dashboard* issue.
- Tick a workflow update, for example `actions/checkout`, under "Pending Approval".
- Run Renovate again. The PR is now created.

With self-hosted Renovate, a ticked checkbox only takes effect **on the next run**. After ticking, use *Run workflow*.

---

## Point 2: Let GitHub CI/CD take over steps

### Step 7. Watch the automated chain
After you merge a Renovate PR, these run in order:
1. **CI** runs on `main`.
2. **Deploy to development** runs the simulated deploy, then a real `/health` check and a smoke test against the running service.

Then run **Release to production** by hand. It pauses on the `production` environment until you approve it in the Actions UI.

### Step 8. Fill in the comparison table
Record in [docs/FINDINGS.md](docs/FINDINGS.md) which of the CLI commands planned in the original document are now handled by Renovate or GitHub Actions.

---

## Point 3: Dashboard and security
### Step 9
Use the permissions you wrote down in Steps 2–6 and complete the security section of [docs/FINDINGS.md](docs/FINDINGS.md).

---

## Things to know
- **Use a PAT or GitHub App token, not `GITHUB_TOKEN`.** PRs created with GitHub's built-in `GITHUB_TOKEN` do not trigger CI, so Renovate's PRs would never be checked.
- **With a PAT, Renovate's PRs are authored by you.** GitHub won't let you approve your own PR, which is why required approvals are set to 0 here. In the org, a GitHub App gives Renovate its own bot identity.
- **Renovate needs Node ≥ 24.22.3.** `renovate-local.sh` downloads a suitable Node through npx, so your local Node version doesn't matter.
- **Plan limits:** on GitHub Free, branch protection and production approval only work on **public** repos. That's why this repo is public. Keep secrets and company code out of it.
