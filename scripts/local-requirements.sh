#!/usr/bin/env bash
# Shared preflight; prints guidance, never installs packages or changes alternatives.
check_local_requirements() {
    local scope=$1 problems=0 tool output
    local tools=(java javac node npm)
    if [[ $scope == full ]]; then tools+=(psql pg_isready createdb keytool); fi
    command -v curl >/dev/null || command -v wget >/dev/null || {
        printf '%s\n' 'BRAK: curl lub wget (pobieranie Maven Wrapper).'; problems=1;
    }
    for tool in "${tools[@]}"; do
        if ! command -v "$tool" >/dev/null; then
            printf 'BRAK: %s\n' "$tool"; problems=1
            continue
        fi
        case $tool in
            java)
                output=$(java -version 2>&1) || output='blad uruchomienia'
                [[ $output == *'version "21.'* ]] || { printf 'WERSJA: java wymaga 21; odczyt: %s\n' "$output"; problems=1; } ;;
            javac)
                output=$(javac -version 2>&1) || output='blad uruchomienia'
                [[ $output == 'javac 21.'* ]] || { printf 'WERSJA: javac wymaga 21; odczyt: %s\n' "$output"; problems=1; } ;;
            node)
                output=$(node --version 2>&1) || output='blad uruchomienia'
                [[ $output == v24.* ]] || { printf 'WERSJA: Node wymaga 24; odczyt: %s\n' "$output"; problems=1; } ;;
            npm)
                npm --version >/dev/null 2>&1 || { printf '%s\n' 'BLAD: npm nie uruchamia sie.'; problems=1; } ;;
            psql)
                output=$(psql --version 2>&1) || output='blad uruchomienia'
                [[ $output == *' 18.'* ]] || { printf 'WERSJA: PostgreSQL/psql - wersja referencyjna 18; odczyt: %s\n' "$output"; problems=1; } ;;
        esac
    done
    if [[ -n ${JAVA_HOME:-} ]]; then
        if [[ ! -x $JAVA_HOME/bin/java || ! -x $JAVA_HOME/bin/javac ]]; then
            printf '%s\n' 'KONFIGURACJA: JAVA_HOME musi wskazywac pelny JDK 21, nie katalog bin ani samo JRE.'
            problems=1
        else
            output=$("$JAVA_HOME/bin/java" -version 2>&1) || output=''
            [[ $output == *'version "21.'* ]] || { printf '%s\n' 'KONFIGURACJA: JAVA_HOME wskazuje inna wersje niz JDK 21.'; problems=1; }
            output=$("$JAVA_HOME/bin/javac" -version 2>&1) || output=''
            [[ $output == 'javac 21.'* ]] || { printf '%s\n' 'KONFIGURACJA: kompilator w JAVA_HOME nie jest javac 21.'; problems=1; }
        fi
    fi
    if [[ $scope == full && $(uname -s) != Darwin ]]; then
        command -v sudo >/dev/null || { printf '%s\n' 'BRAK: sudo (przygotowanie rol i baz jako postgres).'; problems=1; }
    fi
    if (( problems )); then
        printf '\n%s\n' 'Wymagania: Bash, pelny JDK 21 (java+javac+keytool), Node 24 z npm, PostgreSQL 18 z klientami, curl lub wget.'
        printf '%s\n' 'Podpowiedzi ponizej sa tylko poleceniami do recznego wykonania; skrypt niczego nie instaluje.'
        if command -v apt-get >/dev/null; then
            printf '%s\n' \
                'Debian/Ubuntu/pochodne: sudo apt update' \
                'apt-cache policy openjdk-21-jdk nodejs npm postgresql-18 postgresql-client-18' \
                'Jesli repozytoria zawieraja wymagane wersje:' \
                'sudo apt install openjdk-21-jdk nodejs npm postgresql-18 postgresql-client-18 curl ca-certificates sudo' \
                'Wybor Java ORAZ kompilatora (wybierz sciezki JDK 21):' \
                'sudo update-alternatives --config java' \
                'sudo update-alternatives --config javac'
        elif command -v dnf >/dev/null; then
            printf '%s\n' \
                'Fedora/RHEL: dnf info java-21-openjdk-devel nodejs npm postgresql-server postgresql' \
                'Przyklad (najpierw sprawdz wersje Node 24 i PostgreSQL 18):' \
                'sudo dnf install java-21-openjdk-devel nodejs npm postgresql-server postgresql curl sudo' \
                'sudo alternatives --config java' \
                'sudo alternatives --config javac'
        elif command -v brew >/dev/null; then
            printf '%s\n' \
                'macOS/Homebrew: brew install openjdk@21 node@24 postgresql@18' \
                'export JAVA_HOME="$(brew --prefix openjdk@21)/libexec/openjdk.jdk/Contents/Home"' \
                'export PATH="$JAVA_HOME/bin:$(brew --prefix node@24)/bin:$(brew --prefix postgresql@18)/bin:$PATH"' \
                'brew services start postgresql@18'
        elif command -v pacman >/dev/null; then
            printf '%s\n' \
                'Arch: pacman -Si jdk21-openjdk nodejs npm postgresql' \
                'Przyklad (sprawdz wersje repozytorium): sudo pacman -S jdk21-openjdk nodejs npm postgresql curl sudo' \
                'sudo archlinux-java set java-21-openjdk'
        elif command -v pkg >/dev/null; then
            printf '%s\n' \
                'FreeBSD: pkg search openjdk21; pkg search node24; pkg search postgresql18' \
                'Przyklad: sudo pkg install openjdk21 node24 npm-node24 postgresql18-server postgresql18-client curl sudo'
        else
            printf '%s\n' 'Nierozpoznany menedzer pakietow: uzyj pakietow swojej dystrybucji lub archiwow producentow. Nazwy i dostepnosc wersji zaleza od systemu.'
        fi
        printf '\n%s\n' \
            'Uniwersalna konfiguracja w Bash (zastap sciezke katalogiem ZAINSTALOWANEGO JDK 21):' \
            'export JAVA_HOME="/sciezka/do/jdk-21"' \
            'export PATH="$JAVA_HOME/bin:$PATH"' \
            'java -version; javac -version' \
            'JRE nie wystarcza: javac i keytool musza pochodzic z pelnego JDK.' \
            'Nie instaluj nowszej galezi Node zamiast 24. W razie braku wersji w repozytorium:' \
            'https://nodejs.org/en/download (Node 24; np. nvm install 24 && nvm use 24, jesli masz nvm)' \
            'https://adoptium.net/installation/archives/ (JDK 21)' \
            'https://www.postgresql.org/download/ (PostgreSQL 18 dla danego systemu)' \
            'Po poprawkach powtorz: bash scripts/setup-local.sh --check-only'
        return 1
    fi
    printf '%s\n' 'Wymagania narzedziowe spelnione.'
}
