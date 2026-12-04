# service-registry

Repository: [service-registry](https://github.com/RaabadiNCode/service-registry)

Eureka service discovery.

## Build

Require Java 21. The Maven wrapper is included.

```powershell
.\mvnw.cmd verify
```

Depends on the published `com.rnc:parent` POM. `../parent/pom.xml` is an optional local-development lookup; when absent Maven resolves the pinned parent from the configured registry. No sibling checkout is required once the artifacts are published.

For a custom artifact registry, set `MAVEN_REPOSITORY_URL`; add `MAVEN_USERNAME` and `MAVEN_TOKEN` only if authentication is required. Render ignored settings and use them:

```powershell
python build/settings.py
.\mvnw.cmd -s .mvn/settings.local.xml verify
```

Registry credentials are never stored in tracked files. Publication has not been performed; commerce service standalone builds require the internal parent/core artifacts to be published first. In the combined workspace, `platform/pom.xml` offers an optional integration reactor and platform Compose bootstraps local artifacts automatically. Neither is a release-build requirement.

## Delivery

`ci.yml` runs tests/builds on pull requests and main pushes. The manual `release.yml` verifies the application and publishes a SHA-tagged image to GHCR only when triggered in a configured GitHub repository. Repository variables/secrets use the environment names above. No workflow has been executed remotely by this change.

Versions are explicit and independent. Current `SNAPSHOT` versions are development versions. Publish fixed dependency/parent versions and update consumer references before tagging production releases. Licensing and public publication remain user decisions.

## Docker

From this repository root:

```powershell
docker build -t service-registry:local .
```

The Dockerfile uses only files in this repository. For a custom Maven registry, render settings as above and pass them as a build secret:

```powershell
docker build --secret id=maven_settings,src=.mvn/settings.local.xml -t service-registry:local .
```

Alternatively, build/test the jar first, then package that exact jar:

```powershell
.\mvnw.cmd -s .mvn/settings.local.xml verify
docker build --target packaged -t service-registry:local .
```

`development` runs the source watcher; `runtime` builds from source; `packaged` consumes a previously verified jar. The local platform may seed the Maven build image with parent/core artifacts, but a normal independent image build uses public Maven tooling and configured published dependencies.

Development mounts and infrastructure wiring are defined in the optional `platform` integration repository. The runtime image uses a non-root Java 21 JRE. Do not commit `.env` or rendered Maven settings.

## Configuration

Port 8761. Standalone Eureka server configuration lives in `src/main/resources/application.yaml`. Expose operational services only according to the deployment's access policy; local Compose binds the application port to loopback.
