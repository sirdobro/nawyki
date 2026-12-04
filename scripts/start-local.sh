#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."
fail() { printf '%s\n' "$*" >&2; exit 1; }
[[ $# == 0 ]] || fail "Uzycie: bash scripts/start-local.sh"
for tool in java pg_isready psql; do
    command -v "$tool" >/dev/null || fail "Brak $tool. Wykonaj instrukcje wymagan w docs/local-running.md."
done
java_version=$(java -version 2>&1)
[[ $java_version == *'version "21.'* ]] || fail "Wymagana Java 21. Sprawdz java -version i JAVA_HOME."
[[ -f target/nawyki-0.1.0-SNAPSHOT.jar && -f secrets/localhost.p12 ]] || fail "Brak JAR lub certyfikatu. Uruchom bash scripts/setup-local.sh."
if ! pg_isready -h localhost -p 5432 >/dev/null 2>&1; then
    command -v pg_ctlcluster >/dev/null || fail "Uruchom PostgreSQL na porcie 5432."
    sudo pg_ctlcluster 18 main start
fi
export SPRING_DATASOURCE_URL='jdbc:postgresql://localhost:5432/nawyki_local'
export SPRING_DATASOURCE_USERNAME='nawyki_local'
read -rsp 'Haslo PostgreSQL: ' SPRING_DATASOURCE_PASSWORD </dev/tty
printf '\n'
export SPRING_DATASOURCE_PASSWORD
PGPASSWORD=$SPRING_DATASOURCE_PASSWORD psql -X -w -h localhost -U nawyki_local -d nawyki_local -c 'SELECT 1;' >/dev/null || fail "Nie udalo sie polaczyc z baza. Sprawdz haslo i ponow start."
export APP_ALLOWED_ORIGIN='https://localhost:8443'
export SERVER_ADDRESS='127.0.0.1'
export SERVER_PORT='8443'
export SERVER_SSL_ENABLED='true'
export SERVER_SSL_KEY_STORE='file:./secrets/localhost.p12'
export SERVER_SSL_KEY_STORE_TYPE='PKCS12'
export SERVER_SSL_KEY_ALIAS='localhost'
read -rsp 'Haslo magazynu TLS: ' SERVER_SSL_KEY_STORE_PASSWORD </dev/tty
printf '\n'
export SERVER_SSL_KEY_STORE_PASSWORD
printf '%s\n' 'Po starcie otworz https://localhost:8443. Zatrzymanie: Ctrl+C.'
exec java -Xmx384m -jar target/nawyki-0.1.0-SNAPSHOT.jar
