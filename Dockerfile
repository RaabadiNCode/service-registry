# Local platform Compose supplies parent/core artifacts in BUILD_IMAGE.
ARG BUILD_IMAGE=maven:3.9.11-eclipse-temurin-21

# Development only: compile mounted source and restart Java after successful saves.
FROM ${BUILD_IMAGE} AS development
WORKDIR /workspace/app
ENV APP_NAME=service-registry
COPY docker/dev.sh /opt/app/dev.sh
RUN sed -i 's/\r$//' /opt/app/dev.sh && sh -n /opt/app/dev.sh
ENTRYPOINT ["sh", "/opt/app/dev.sh"]

FROM ${BUILD_IMAGE} AS build
WORKDIR /workspace/app
COPY pom.xml pom.xml
COPY src src
RUN mvn -B -ntp -DskipTests package

FROM eclipse-temurin:21-jre-jammy AS runtime
RUN apt-get update && apt-get install -y --no-install-recommends curl && \
    rm -rf /var/lib/apt/lists/* && \
    useradd --uid 10001 --user-group --create-home app
WORKDIR /app
ENV JAVA_TOOL_OPTIONS="-Duser.timezone=Asia/Kolkata"
COPY --from=build --chown=10001:10001 /workspace/app/target/*.jar /app/app.jar
USER 10001:10001
EXPOSE 8761
ENTRYPOINT ["java", "-jar", "/app/app.jar"]
