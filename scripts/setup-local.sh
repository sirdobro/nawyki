#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."
fail() { printf '%s\n' "$*" >&2; exit 1; }
mode=${1:-}
[[ $# -le 1 && ( -z $mode || $mode == --build-only ) ]] || fail "Uzycie: bash scripts/setup-local.sh [--build-only]"
for tool in java javac node npm; do
    command -v "$tool" >/dev/null || fail "Brak $tool. Zainstaluj JDK 21 oraz Node 24 z npm."
done
java_version=$(java -version 2>&1)
[[ $java_version == *'version "21.'* ]] || fail "Wymagana Java 21. Sprawdz java -version i JAVA_HOME."
[[ $(javac -version 2>&1) == 'javac 21.'* ]] || fail "Wymagany kompilator javac 21."
[[ $(node --version) == v24.* ]] || fail "Wymagany Node.js 24."
export MAVEN_OPTS=${MAVEN_OPTS:--Xmx384m}

if [[ $mode != --build-only ]]; then
    [[ $EUID -ne 0 ]] || fail "Uruchom jako zwykly uzytkownik, bez sudo. Skrypt poprosi o sudo tylko dla PostgreSQL."
    for tool in psql pg_isready keytool sudo; do
        command -v "$tool" >/dev/null || fail "Brak $tool. Wymagane: PostgreSQL z klientem, JDK 21 i sudo."
    done
    if ! pg_isready -h localhost -p 5432 >/dev/null 2>&1; then
        command -v pg_ctlcluster >/dev/null || fail "Uruchom lokalny PostgreSQL na porcie 5432 i powtorz skrypt."
        sudo pg_ctlcluster 18 main start
    fi
    pg_isready -h localhost -p 5432 >/dev/null || fail "PostgreSQL nie odpowiada na porcie 5432."
    if [[ $(sudo -u postgres psql -X -tAc "SELECT 1 FROM pg_roles WHERE rolname='nawyki_local'") != 1 ]]; then
        sudo -u postgres psql -X -v ON_ERROR_STOP=1 -c 'CREATE ROLE nawyki_local LOGIN;'
        printf '%s\n' 'Ustaw haslo nowej roli PostgreSQL nawyki_local:'
        sudo -u postgres psql -X -v ON_ERROR_STOP=1 -c '\password nawyki_local'
    else
        printf '%s\n' 'Rola nawyki_local istnieje; jej haslo pozostaje bez zmian.'
    fi
    for database in nawyki_local nawyki_test; do
        if [[ $(sudo -u postgres psql -X -tAc "SELECT 1 FROM pg_database WHERE datname='$database'") != 1 ]]; then
            sudo -u postgres createdb -O nawyki_local "$database"
        else
            owner=$(sudo -u postgres psql -X -tAc "SELECT pg_get_userbyid(datdba) FROM pg_database WHERE datname='$database'")
            [[ $owner == nawyki_local ]] || fail "Baza $database ma innego wlasciciela. Nie zmieniono jej; sprawdz konfiguracje."
        fi
    done
    mkdir -p secrets
    if [[ ! -e secrets/localhost.p12 ]]; then
        printf '%s\n' 'Ustaw haslo lokalnego magazynu TLS (co najmniej 6 znakow):'
        (umask 077; keytool -genkeypair -alias localhost -keyalg RSA -keysize 2048 -validity 365 -storetype PKCS12 -keystore secrets/localhost.p12 -dname "CN=localhost" -ext "SAN=dns:localhost,ip:127.0.0.1")
    else
        printf '%s\n' 'Certyfikat secrets/localhost.p12 istnieje; nie zostanie zastapiony.'
    fi
fi

printf '%s\n' 'Budowanie interfejsu...'
(cd frontend; npm ci; npm run build)
mkdir -p src/main/resources/static
cp -R frontend/dist/. src/main/resources/static/
printf '%s\n' 'Budowanie JAR bez wykonywania testow...'
bash ./mvnw -B -ntp -DskipTests package
printf '%s\n' 'Build zakonczony. Testy: docs/local-running.md.'
if [[ $mode != --build-only ]]; then
    printf '%s\n' 'Start: bash scripts/start-local.sh'
fi
