# Push-to-Deploy

A reference CI/CD pipeline: every merge to `main` is tested, scanned, built into a container image, deployed to staging, and (after one approval click) to production. Rollback is one step.

```
pull request ──► Test ─┐
                       ├─► Build + image scan ─► Staging ─► (approval) ─► Production
                Security scans ─┘                                 └─ auto-restore if unhealthy
```

## What each gate catches

| Gate | Tool | Blocks the merge when |
|---|---|---|
| Test | `node --test` | any test fails |
| Secret scan | Gitleaks | a key, token or password is committed |
| Static analysis | Semgrep (`p/javascript` + `.semgrep/`) | unsafe patterns such as `eval()` |
| Dependency audit | `npm audit` | a high or critical advisory is found |
| Filesystem and image scan | Trivy | HIGH or CRITICAL vulnerabilities or misconfigurations |
| Smoke test | `scripts/smoke-test.sh` | `/health` fails or the wrong build is live |

## Repository layout

- `src/`, `test/`: the sample service (zero dependencies, so scans stay quiet and fast).
- `Dockerfile`, `docker-compose.yml`: non-root image, read-only filesystem, dropped capabilities, health check.
- `.github/workflows/ci-cd.yml`: the pipeline. `deploy.yml` is reused for staging and production. `rollback.yml` is a manual rollback.
- `scripts/`: `deploy.sh`, `rollback.sh`, `smoke-test.sh`, `ssh-setup.sh`, and `ci-local.sh` (runs the gates on your machine).
- `evidence/`: logs from the pre-handover verification run.

## Setup (about 30 minutes)

1. **Push this repo to GitHub.** Make the default branch `main`.
2. **Create two environments** (Settings → Environments): `staging` and `production`. Add *required reviewers* to `production`; this is the approval step.
3. **Add to each environment:**
   - Secret `DEPLOY_SSH_KEY`: private key of a deploy-only user.
   - Variables `DEPLOY_HOST`, `DEPLOY_USER`, `APP_URL`, and (recommended) `DEPLOY_KNOWN_HOSTS` from `ssh-keyscan <host>`.
4. **Prepare each server:** Docker with Compose v2, and the deploy user in the `docker` group.
5. **Protect `main`** (Settings → Branches): require pull requests and the checks *Test*, *Security scans* and *Build and scan image*.
6. **Open a pull request.** The first green run is your baseline.

## Rolling back

Actions → *rollback* → Run workflow → choose the environment. The previous image is restored and smoke-tested. A failed deploy also restores the previous image on its own.

## Adapting to another target

Only `scripts/deploy.sh` and `scripts/rollback.sh` know about the host. For ECS, Cloud Run or Kubernetes, replace those two scripts and keep the gates unchanged.

## Known limits

- Version pins (`gitleaks`, `semgrep`, `trivy-action`) should be refreshed by Dependabot; confirm they resolve on your first run.
- One host per environment, no blue/green. Use a load balancer or your platform's rollout strategy for zero-downtime guarantees.
- The deploy token is the short-lived `GITHUB_TOKEN`; the server logs in to GHCR for the duration of the deploy.
