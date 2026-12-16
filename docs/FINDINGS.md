# Renovate Evaluation: Findings

_Fill this in while working through the README. Anything marked "Expected" is a prediction; replace it with what you observed._

**Repo tested:** `devMali2/renovate-playground` · **Renovate version:** 45.38.0 (self-hosted, open source) · **Date:** 2026-12-16 (in progress)

---

## 1. How Renovate works

| What was checked | Expected | Observed |
|---|---|---|
| Local scan finds outdated dependencies | Yes: 15 npm packages and the Node version | Yes, 16 dependencies with updates |
| Dependency Dashboard issue is created | Yes | Yes, issue #4 |
| Minor and patch updates arrive as one grouped PR | Yes | Yes, PR #3 (8 packages) |
| Security PR for lodash | Yes, labelled `security` | Yes, PR #2. Also one for express, PR #1. |
| Major updates wait for approval on the dashboard | Yes | Yes, 10 updates (majors and workflow actions) listed as pending |
| CI runs on Renovate PRs | Yes, with a PAT. No, with `GITHUB_TOKEN`. | Yes with a PAT, on PRs #1 to #3. `GITHUB_TOKEN` not tested. |
| Merging is always done by hand (no automerge) | Yes | |
| Other PRs are rebased after a merge | On the next Renovate run | |
| A closed PR's version is ignored afterwards | Yes | |
| Ticking a dashboard checkbox takes effect | On the next run only | Jest 30 ticked; waiting for a scheduled run |
| Renovate starts on its own from the cron schedule | Yes | Not yet. With `0 */2 * * *`, the 14:00 and 16:00 UTC slots had not run by 17:20 UTC. Schedule moved to :17 and :47. |
| Merging a Renovate PR triggers deploy and health check | Yes | Yes, after merging PR #2 (deploy is simulated, health check is real) |

Screenshots: dashboard issue, grouped PR, security PR, a failing PR blocked by branch protection.

---

## 2. Which planned CLI steps GitHub CI/CD already covers

| Command planned in the original doc | Covered by | Custom CLI still needed? |
|---|---|---|
| `devauto repos` | Renovate's repo list / GitHub search | |
| `devauto deps scan` | Renovate run plus Dependency Dashboard | |
| `devauto deps review` | Renovate PRs (release notes and changelogs) | |
| `devauto deps validate` | `ci.yml` as a required check | |
| `devauto deploy --env dev` | Deploy workflow on merge (org: existing Serverless deploy) | |
| `devauto health --env dev` | Health-check job after the deploy | |
| Release PR from dev to main | Workflow, or opened by hand | |
| Production approval | GitHub Environment `production` with required reviewers | |

**Check for the org:**
- [ ] Does the org's GitHub plan support required reviewers on environments for **private** repos?
- [ ] Do the existing org CI pipelines run on `pull_request`, so they run on Renovate's PRs?

**Conclusion:**

---

## 3. Custom dashboard: is it needed, and what is the security cost?

**Is the built-in Dependency Dashboard issue enough for one repo?** Yes / No, because:

**Is a view across all repos needed?** Yes / No. Use case:

### Permissions actually needed

| Identity | Permission | Read / Write | Needed for |
|---|---|---|---|
| Renovate bot | Contents | Write | Pushing update branches |
| Renovate bot | Pull requests | Write | Opening and updating PRs |
| Renovate bot | Issues | Write | Dependency Dashboard |
| Renovate bot | Commit statuses | Write | Posting the `renovate/stability-days` pass or pending status for the `minimumReleaseAge` rule. Missing it made runs abort with "Repository has changed during renovation" (found in testing). |
| Renovate bot | Workflows | Write | Only for updating GitHub Actions versions. Consider leaving this out. |
| Renovate bot | Dependabot alerts | Read | Security PRs |
| Custom dashboard | Metadata, PRs, Issues, Checks, Commit statuses, Actions, Dependabot alerts | **Read only** | Cross-repo view |

### Scheduling
GitHub's cron is best-effort: runs can start late or be skipped, especially on the hour. That is acceptable for daily or weekly dependency updates, but not for time-critical jobs. Use an off-peak minute.

### Security considerations for the org rollout
- **Identity:** use a GitHub App owned by the org, not a personal token. App tokens are short-lived, have narrow permissions, aren't tied to one employee, and are recorded in the audit log.
- **Dashboard is read-only:** merging and approving stay in GitHub, so branch protection always applies.
- **Tokens:** a small backend holds them, never the browser. The dashboard binds to `localhost` only. Keep tokens in environment variables or the Keychain, never in code.
- **Install scripts:** Renovate branches live inside the repo, so PR CI can read repo secrets.
  - Keep deploy and AWS secrets in protected environments only.
  - Keep `minimumReleaseAge` on.
- **Workflow-file updates:** the `workflow` permission lets the bot change CI itself. Grant it only if needed, and keep these updates behind dashboard approval.
- **Private registries:** use Renovate `hostRules` with encrypted secrets.
- **Licence:** Renovate is AGPL-3.0. Using it unmodified is fine, but get org sign-off.
- **Dependabot:** don't run overlapping Dependabot version updates; keep Dependabot alerts on.

---

## Recommendation for the org pilot
