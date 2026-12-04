# service-registry

Repository: [service-registry](https://github.com/RaabadiNCode/service-registry)

Eureka service discovery.

## Build

Require Java 21. The Maven wrapper is included.

```powershell
.\mvnw.cmd verify
```

Depends on `com.rnc:parent` POM. `../parent/pom.xml` is an optional local-development lookup; when absent Maven resolves the pinned parent from the configured registry. No sibling checkout is required once the artifacts are published.

## Local development

Install `parent` into your local Maven cache first (`.\mvnw.cmd -N install` from its root). User-service also needs `core` installed (`.\mvnw.cmd install` from its root). Then run this repository's Maven verification normally. The combined workspace offers `.\mvnw.cmd verify` from `platform`.

Platform Compose installs parent/core in its local build image automatically, so current Docker development needs no artifact registry setup. A clean standalone checkout still needs its documented Maven artifacts available; public GitHub source alone does not publish those artifacts.

## Current scope

Run relevant checks manually. CI/CD, registry credential helpers, artifact/image publishing and deployment automation are deferred until deployment/release work is requested. No license has been selected.

## Docker

For local development with the sibling repositories checked out, run from `platform`:

```powershell
docker compose -f compose.yml -f compose.dev.yml up -d --build
```

Source/POM bind mounts and `docker/dev.sh` rebuild code and restart only Java after a successful save. The container stays running; a failed later build keeps the previous application running until a corrected save. This is local development reload.

This repository owns its Dockerfile and source build context. It has `development` (source watcher), `build` (Maven packaging), and `runtime` (non-root Java 21 JRE) stages. Base Compose uses runtime images; the overlay selects development images. There are no CI-only packaging stages or registry publishing steps. Standalone image builds still need parent/core artifacts resolvable inside the Maven build image; use the platform's local dependency bootstrap during development.

Do not commit `.env`, local Maven settings or build output.

## Configuration

Port 8761. Standalone Eureka server configuration lives in `src/main/resources/application.yaml`. Expose operational services only according to the deployment's access policy; local Compose binds the application port to loopback.
