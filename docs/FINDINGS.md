# Renovate Evaluation: Findings

_Fill this in while working through the README. Anything marked "Expected" is a prediction; replace it with what you observed._

**Repo tested:** `<owner>/renovate-playground` · **Renovate version:** 45.38.0 (self-hosted, open source) · **Date:**

---

## 1. How Renovate works

| What was checked | Expected | Observed |
|---|---|---|
| Local scan finds outdated dependencies | Yes: 15 npm packages and the Node version | |
| Dependency Dashboard issue is created | Yes | |
| Minor and patch updates arrive as one grouped PR | Yes | |
| Security PR for lodash | Yes, labelled `security` | |
| Major updates wait for approval on the dashboard | Yes | |
| CI runs on Renovate PRs | Yes, with a PAT. No, with `GITHUB_TOKEN`. | |
| Merging is always done by hand (no automerge) | Yes | |
| Other PRs are rebased after a merge | On the next Renovate run | |
| A closed PR's version is ignored afterwards | Yes | |
| Ticking a dashboard checkbox takes effect | On the next run only | |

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
| Renovate bot | Workflows | Write | Only for updating GitHub Actions versions. Consider leaving this out. |
| Renovate bot | Dependabot alerts | Read | Security PRs |
| Custom dashboard | Metadata, PRs, Issues, Checks, Actions, Dependabot alerts | **Read only** | Cross-repo view |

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
