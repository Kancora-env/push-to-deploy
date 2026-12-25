# Evidence index

Run date: 2026-12-25, in a sandbox (Node 22, Linux). Tool versions: see `tools.txt`.

## What was run

| File | What it shows |
|---|---|
| `pipeline-green.log`, `pipeline-green/summary.tsv` | Healthy code through test, secret scan, static analysis, dependency audit and a live smoke test. All pass. |
| `gate-test-fails.log` | A broken assertion fails the test stage (pipeline exit 1). |
| `gate-secret-fails.log` | A committed fake GitHub token is caught by Gitleaks (rule `github-pat`, exit 1). |
| `gate-sast-fails.log` | `eval()` on request input is caught by Semgrep (rule `no-eval`, exit 1). |
| `workflow-lint.log` | `actionlint` reports no problems in the three workflow files. |
| `dockerfile-misconfig.log` | Trivy misconfiguration and secret scan of the Dockerfile and repo: 0 findings. |

Timings are local wall-clock milliseconds, not GitHub Actions run times. Semgrep start-up dominates (about 25 s); everything else together is under 2 s.

## What was NOT run

- A real GitHub Actions run. No repository or runner was available.
- `docker build` and the Trivy image scan. Docker is not installed here.
- Trivy vulnerability scanning. It needs a database download that this environment cannot reach.
- A real SSH deploy, health-based auto-restore, or rollback. These need a target server; `scripts/deploy.sh` and `scripts/rollback.sh` are untested against a host.
- Semgrep registry rules (`p/javascript`). Only the local rules in `.semgrep/` ran.
- Action version tags (`trivy-action@0.28.0`, `semgrep:1.97.0`, `gitleaks:v8.21.2`). The Gitleaks and Semgrep versions were installed and run here; the container tags and `trivy-action` tag are unconfirmed.

Close these gaps in the first live review session by pushing the repo to a GitHub test repository.
