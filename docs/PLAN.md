# service-registry plan

Last updated: 2026-12-04 (Asia/Kolkata)

| Work | Status | Evidence / next action |
|---|---|---|
| Independent repository layout and local build | Implemented; local checks passed | Workspace verify packaged the application and its context test passed. Live container/discovery checks remain pending. |
| CI/CD, registries and release automation | Deferred | Revisit when deployment/release work is requested; current development uses local Maven/Docker builds. |
| Runtime verification | Pending: Docker daemon unavailable; full authenticated user flow remains unverified | Do not equate unit tests or Compose validation with live operation. |

For the complete local integration ledger, read `../platform/docs/PROJECT_PLAN.md` from a checkout of the surrounding workspace. This repository can be reviewed/built without that workspace; keep this local plan current after each coherent change.

2026-12-04: Repository layout/build/instructions and local verification completed under integration task M-01. Six local Git repositories initialized on main; no remote or commits created. Workspace verify packaged the application and its context test passed. Live container/discovery checks remain pending. Next: configure/authorize registry delivery, and perform applicable live checks.

2026-12-04 R-09: Public source publication to `RaabadiNCode/service-registry` is authorized. Current source/exclusions are being reviewed and staged; browser GitHub sign-in is required. No remote publication or commit claimed yet. Maven/package/image registry publishing remains separate.

2026-12-04 R-09: GitHub repository `RaabadiNCode/service-registry` was created and verified Public in the organization UI. The reviewed initial source is staged; initial commit, origin link and main push are being completed. No Maven packages or container images published.

2026-12-04 R-09: Initial source committed on `main` with GitHub noreply metadata and `origin` linked to `https://github.com/RaabadiNCode/service-registry.git`. The public repository exists. Source push is blocked: the native Git push probe failed with `getaddrinfo() thread failed to start` before reaching GitHub. No source upload, remote workflow run, Maven package or image publication is claimed. Next: run ordinary `git push -u origin main` from a network-enabled terminal for each repository, then verify remote HEAD/upstream and update this plan.

2026-12-04 R-10: Removed GitHub Actions workflows and unused publication/registry setup. Application Dockerfiles retain local runtime/development targets and source reload, with the CI-only packaged target removed. Public RaabadiNCode repositories are required for new authorized standalone components. Both base/development Compose render successfully with example environment values; files, mounts, local dependency bootstrap, Keycloak and data identities are unchanged. All six Maven POMs parse; Docker-stage/removal/policy checks pass. New image builds/startup are blocked by Docker daemon access, and native Git network access fails with getaddrinfo() thread failed to start. Remote cleanup requires pushing the committed changes from a network-enabled terminal. Deployment/release automation is deferred until requested.

2026-12-04 R-10 verification: offline Maven reactor `validate` passed for all six projects, using invocation-only `aether.syncContext.named.factory=rwlock-local` and `aether.syncContext.named.nameMapper=discriminating` to avoid restricted cache file locks. No application tests were rerun for this tooling/documentation change. Both Compose models and static removal/stage/policy checks passed; new image execution and remote push remain environment-blocked.
