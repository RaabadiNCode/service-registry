# syntax=docker/dockerfile:1
# Default: standard Maven image. Local platform Compose optionally seeds artifacts.
ARG BUILD_IMAGE=maven:3.9.11-eclipse-temurin-21
FROM ${BUILD_IMAGE} AS development
WORKDIR /workspace/app
ENV APP_NAME=service-registry
COPY docker/dev.sh /opt/app/dev.sh
RUN sed -i 's/\r$//' /opt/app/dev.sh && sh -n /opt/app/dev.sh
ENTRYPOINT ["sh", "/opt/app/dev.sh"]

FROM development AS build
COPY pom.xml pom.xml
COPY src src
RUN --mount=type=secret,id=maven_settings \
    if [ -f /run/secrets/maven_settings ]; then \
        mvn -B -ntp -s /run/secrets/maven_settings -DskipTests package; \
    else mvn -B -ntp -DskipTests package; fi

FROM eclipse-temurin:21-jre-jammy AS base
RUN apt-get update && apt-get install -y --no-install-recommends curl && \
    rm -rf /var/lib/apt/lists/* && \
    useradd --uid 10001 --user-group --create-home app
WORKDIR /app
ENV JAVA_TOOL_OPTIONS="-Duser.timezone=Asia/Kolkata"
USER 10001:10001
EXPOSE 8761
ENTRYPOINT ["java", "-jar", "/app/app.jar"]

# CI can package the exact jar that passed verify without recompiling it in Docker.
FROM base AS packaged
COPY --chown=10001:10001 target/*.jar /app/app.jar

FROM base AS runtime
COPY --from=build --chown=10001:10001 /workspace/app/target/*.jar /app/app.jar
