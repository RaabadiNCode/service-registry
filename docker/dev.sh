#!/bin/sh
# Development only: poll bind-mounted sources, rebuild, then replace the JVM.
# Keep the last working application alive when a later compilation fails.
set -eu

service=${APP_NAME:-application}

cd /workspace/app
app_pid=
poll_interval=${DEV_POLL_INTERVAL:-2}
case "$poll_interval" in
    ''|*[!0-9]*|0) printf 'DEV_POLL_INTERVAL must be a positive integer\n' >&2; exit 2 ;;
esac

stop_application() {
    if [ -n "$app_pid" ]; then
        kill -TERM "$app_pid" 2>/dev/null || true
        attempts=0
        while kill -0 "$app_pid" 2>/dev/null && [ "$attempts" -lt 20 ]; do
            sleep 1
            attempts=$((attempts + 1))
        done
        if kill -0 "$app_pid" 2>/dev/null; then
            kill -KILL "$app_pid" 2>/dev/null || true
        fi
        wait "$app_pid" 2>/dev/null || true
        app_pid=
    fi
}

trap 'stop_application; exit 0' INT TERM
trap stop_application EXIT

source_fingerprint() {
    {
        find pom.xml src -type f -exec sha256sum {} +
        if [ -f /dependencies/parent/pom.xml ]; then
            sha256sum /dependencies/parent/pom.xml
        fi
        if [ -f /dependencies/core/pom.xml ]; then
            find /dependencies/core/pom.xml /dependencies/core/src -type f -exec sha256sum {} +
        fi
    } | LC_ALL=C sort | sha256sum | cut -d ' ' -f 1
}

build_application() {
    printf '\n[%s] Building mounted sources...\n' "$service"
    if [ -f /dependencies/parent/pom.xml ]; then
        mvn -B -ntp -f /dependencies/parent/pom.xml -N -DskipTests install || return 1
    fi
    if [ -f /dependencies/core/pom.xml ]; then
        mvn -B -ntp -f /dependencies/core/pom.xml -DskipTests clean install || return 1
    fi
    mvn -B -ntp -DskipTests clean package || return 1

    # The running JVM reads a separate copy, never the jar Maven is rebuilding.
    set -- target/*.jar
    if [ "$#" -ne 1 ] || [ ! -f "$1" ]; then
        printf '[%s] Expected one executable jar in target.\n' "$service" >&2
        return 1
    fi
    cp "$1" /tmp/rnc-app.next.jar || return 1
}

start_application() {
    mv /tmp/rnc-app.next.jar /tmp/rnc-app.jar
    printf '[%s] Starting Java application; container stays running.\n' "$service"
    java -jar /tmp/rnc-app.jar &
    app_pid=$!
}

fingerprint=$(source_fingerprint)
build_application
start_application

while true; do
    sleep "$poll_interval"
    if ! kill -0 "$app_pid" 2>/dev/null; then
        exit_code=0
        wait "$app_pid" || exit_code=$?
        app_pid=
        printf '[%s] Application exited (status %s).\n' "$service" "$exit_code" >&2
        [ "$exit_code" -ne 0 ] || exit_code=1
        exit "$exit_code"
    fi

    current=$(source_fingerprint)
    if [ "$current" != "$fingerprint" ]; then
        # Coalesce a burst of editor saves before building.
        sleep 1
        fingerprint=$(source_fingerprint)
        if build_application; then
            stop_application
            start_application
        else
            printf '[%s] Build failed; keeping the previous application. Save a correction to retry.\n' "$service" >&2
        fi
    fi
done
