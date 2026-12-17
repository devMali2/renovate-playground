# Renovate Evaluation: Findings

**Tested on:** `devMali2/renovate-playground`, a public sample repo with no company code
**Renovate:** version 45, open source, running in GitHub Actions
**Dates:** 2026-12-16 to 2026-12-17

## Summary

Renovate works for our needs. It finds outdated and vulnerable packages, opens update PRs, and can merge small updates by itself once the tests pass. GitHub Actions handles testing, deployment and production approval, so most of the planned custom CLI is not needed.

During the test, open security alerts fell from **18 (5 high) to 4 (none high)**.

**Recommendation:** pilot on one organization repo, use Renovate's built-in dashboard, and do not build a custom one now.

**Decisions needed from the manager:**
1. May minor and patch updates merge automatically when CI passes? The original plan requires a developer to review every update.
2. Should we self-host Renovate in GitHub Actions, or use the hosted Renovate app?
3. Is Renovate's AGPL-3.0 licence acceptable for use as an unmodified tool?
4. Which repo should be the pilot?

## 1. How Renovate works

| What was checked | Result |
|---|---|
| Finds outdated packages | Yes |
| Starts from a timer and opens PRs by itself | Yes: PRs #6, #7 and #8. The timer is often late (see below). |
| Security fixes get their own PR | Yes: lodash (#2) and express (#1) |
| Minor and patch updates are grouped into one PR | Yes: PR #3 (8 packages) |
| Minor and patch updates merge by themselves after CI passes | Yes: PR #7, with no manual step |
| Major updates get a PR but wait for a person | Yes: PRs #10 to #15 |
| A breaking update is blocked | Yes: PR #6 (jest 30) failed CI and could not be merged |
| A failed PR recovers once the cause is fixed | Yes: PR #6 passed after PR #3 updated ts-jest and a retry was requested |
| A PR closed without merging stays closed | Yes: PR #8 (dotenv 18). Renovate then ignores **all** future 18.x releases unless the PR is renamed or recreated from the dashboard. |

**Timer reliability:** the schedule asks for two runs an hour, but GitHub started only two in about 12 hours (00:37 and 06:38 UTC on 2026-12-17). Renovate now also runs after every merge. This suits daily or weekly updates, but not exact timing.

## 2. What GitHub CI/CD already covers

| Planned in the original document | Covered by | Custom CLI needed? |
|---|---|---|
| `devauto repos` | Renovate's repository list (tested with one repo) | No |
| `devauto deps scan` | Renovate and its dashboard | No |
| `devauto deps review` | Renovate PRs with release notes | No |
| `devauto deps validate` | CI on every PR, required before merging | No |
| `devauto deploy --env dev` | Deploy workflow after each merge (simulated here) | No |
| `devauto health --env dev` | Health check after the deploy (run against the real sample service) | No |
| Release PR from development to main | Not tested; the sample repo has only `main` | To be decided |
| Production approval | GitHub environment approval; the release waited until it was approved | No |

## 3. Dashboard and security

**Dashboard:** Renovate keeps a "Dependency Dashboard" issue in the repo, listing open, waiting and closed updates. That is enough for one repo. A custom dashboard is only worth building for a single view across many repos, and it should be read-only.

### Permissions needed

| Used by | Permission | Access | Why |
|---|---|---|---|
| Renovate | Contents | Write | Push update branches and merge |
| Renovate | Pull requests | Write | Open and update PRs |
| Renovate | Issues | Write | Maintain the dashboard |
| Renovate | Commit statuses | Write | Report the release-age check. Without it, runs stopped partway. |
| Renovate | Dependabot alerts | Read | Create security PRs |
| Renovate | Workflows | Write | Only to update GitHub Actions versions. It allows changes to CI, so leave it out if not needed. |
| Custom dashboard, if built | Metadata, PRs, issues, checks, commit statuses, Actions, Dependabot alerts | Read only | Show status across repos |

### Security rules for the organization
- **Use an organization-owned GitHub App, not a personal token.** Its tokens are short-lived and are not tied to one employee.
- **Keep AWS and deploy secrets out of PR checks.** A malicious package could run code during CI and read them.
- **Keep the 3-day wait on new releases.** It lowers the risk of installing a compromised version.
- **Require a second person for production.** In this test the same person started and approved the release. Turn on "Prevent self-review".
- **Automatic merging relies on good tests.** Enable it only on repos with solid CI coverage.
- **Never expose tokens in a browser or in code.**
- **Do not run Dependabot version updates alongside Renovate.** Keep Dependabot alerts on.

## Not tested
- Real AWS or Serverless deployment
- Private repos and private npm packages
- A GitHub App token (a personal token was used)
- Automatic merging of a security PR (both were merged by hand before automatic merging was turned on)
- Several repos at once

## Before the pilot
- [ ] Get the four decisions above
- [ ] Confirm the organization's GitHub plan supports branch protection and required reviewers on private repos
- [ ] Confirm the pilot repo's CI runs on pull requests and covers lint, tests and build
- [ ] Create the GitHub App with the permissions listed above
