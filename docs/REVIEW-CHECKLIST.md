# Live review checklist

Walk through these with the client. Each item has a place to look.

- [ ] A failing test blocks a merge (`evidence/gate-test-fails.log`)
- [ ] A committed secret blocks a merge (`evidence/gate-secret-fails.log`)
- [ ] Unsafe code blocks a merge (`evidence/gate-sast-fails.log`)
- [ ] The workflow files are valid (`evidence/workflow-lint.log`)
- [ ] The Dockerfile passes configuration checks (`evidence/dockerfile-misconfig.log`)
- [ ] The healthy path passes every gate (`evidence/pipeline-green.log`, `summary.tsv`)
- [ ] Production needs a named approver (README, setup step 2)
- [ ] Rollback is one click (`.github/workflows/rollback.yml`)
- [ ] Open items agreed: deploy target, environment names, approvers, notification channel
