# Lokalne budowanie i uruchamianie w Linuksie

Te same źródła służą do lokalnego budowania i automatycznego wdrażania.
GitHub Actions buduje i testuje obraz, a VPS pobiera gotowe wydania.
Uruchomienie lokalne nie wymaga GitHuba, Dockera, Cloudflare ani Caddy.
Procedurę sprawdzono na Kali GNU/Linux Rolling 2026.3 dnia 04-12-2026:
zbudowano React i JAR, uruchomiono lokalny HTTPS, potwierdzono zapis i trwałość danych
po restarcie oraz synchronizację widoków. Przeszło 64 testy Java i 11 JavaScript.
Skrypt uruchomieniowy został sprawdzony ręcznie; diagnostyka i build-only również w CI.
Nie oznacza to przetestowania wszystkich sugerowanych dystrybucji.

## Wymagania i źródła

JDK 21 (java, javac, keytool), Node.js 24 z npm, PostgreSQL 18,
klient psql, unzip i dostęp do internetu przy pobieraniu zależności.
Maven Wrapper pobierze Maven 3.9.11. Nie trzeba instalować Mavena ani Gita.
Kali domyślnie używa Zsh; skrypty uruchamiaj przez bash. Ręczne polecenia z read poniżej także wykonuj po wpisaniu bash.
Wersje sprawdzisz przez java -version, javac -version, node --version,
npm --version i psql --version. Ustaw JAVA_HOME na JDK 21, jeśli wskazuje inną wersję.

Pobierz Code -> Download ZIP z https://github.com/sirdobro/nawyki.
Rozpakuj archiwum i przejdź do katalogu zawierającego pom.xml:

```bash
unzip nawyki-main.zip
cd nawyki-main
chmod +x mvnw
```

## Szybka instalacja i ponowne uruchamianie

Po zainstalowaniu wymaganych narzędzi, jako zwykły użytkownik w katalogu źródeł:

```bash
bash scripts/setup-local.sh
bash scripts/start-local.sh
```

Przed instalacją można wykonać samą diagnostykę:

```bash
bash scripts/setup-local.sh --check-only
```

Raport zbiera wszystkie brakujące narzędzia i niezgodne wersje, w tym javac,
keytool oraz JAVA_HOME. Podaje sugerowane polecenia dla apt, dnf, Homebrew,
pacman i pkg albo odsyła do instalacji producenta. Nazwy pakietów i dostępność
wersji zależą od repozytoriów systemu: sprawdź je przed instalacją. Instrukcje
wyboru java i javac nie są wykonywane automatycznie. Pełny JDK 21 jest wymagany,
samo środowisko JRE nie wystarcza. Przykłady instalacji:
[JDK](https://adoptium.net/installation/archives/),
[Node](https://nodejs.org/en/download),
[PostgreSQL](https://www.postgresql.org/download/).

setup-local.sh sprawdza JDK 21 i Node 24, uruchamia PostgreSQL na Kali/Debian,
a na innych systemach wymaga wcześniej uruchomionego serwera PostgreSQL na localhost:5432;
tworzy brakującą rolę nawyki_local i dwie bazy, przygotowuje certyfikat oraz buduje
React i JAR. Nie instaluje pakietów systemowych: ich wersje i polecenia zależą od dystrybucji.
Na systemach uniksowych z kontem systemowym postgres używa sudo -u postgres;
na macOS z Homebrew używa bieżącego użytkownika jako administratora lokalnej bazy.
Przy niestandardowym uwierzytelnieniu trzeba najpierw przygotować dostęp administratora.
Nie deklarujemy przetestowania wszystkich odmian Uniksa; potwierdzony ręcznie jest start na Kali.
Poprosi w razie potrzeby o sudo, hasło nowej roli bazy i hasło nowego magazynu certyfikatu.
Ponowne wykonanie zachowuje istniejące bazy, hasło roli i certyfikat.
Nie usuwa danych i nie wykonuje testów. Hasła nie są zapisywane w skryptach.

start-local.sh uruchamia przygotowaną aplikację, prosząc o hasło PostgreSQL
i magazynu TLS. Po restarcie VM wystarczy ponownie wykonać tylko ten skrypt.
Nie uruchamiaj go przez sudo. Dla tej konfiguracji używaj https://localhost:8443.
Ostrzeżenie przeglądarki o własnym certyfikacie jest oczekiwane.

Do samego budowania, bez tworzenia baz i certyfikatu, służy
`bash scripts/setup-local.sh --build-only`. Ten wariant wykonuje również CI.
Pozostałe sekcje wyjaśniają czynności wykonywane przez skrypty i osobne testowanie.

## Bazy danych

Na Kali/Debian uruchom zainstalowany klaster PostgreSQL, jeśli jest zatrzymany:

```bash
pg_lsclusters
sudo pg_ctlcluster 18 main start
sudo -u postgres psql
```

W psql wykonaj poniższe polecenia. Przy \password ustaw własne hasło.
Nie używaj istniejącej bazy z innymi danymi.

```sql
CREATE ROLE nawyki_local LOGIN;
\password nawyki_local
CREATE DATABASE nawyki_local OWNER nawyki_local;
CREATE DATABASE nawyki_test OWNER nawyki_local;
\q
```

Sprawdź połączenie (hasło podajesz interaktywnie):

```bash
psql -h localhost -U nawyki_local -d nawyki_local -c "SELECT current_user, current_database();"
```

## Budowanie

W katalogu źródeł wykonuj kolejno, przerywając po każdym błędzie:

```bash
cd frontend
npm ci
npm run build
cd ..
mkdir -p src/main/resources/static
cp -R frontend/dist/. src/main/resources/static/
./mvnw -B -ntp -DskipTests package
```

Ostatnie polecenie buduje JAR bez wykonywania testów. Pełna weryfikacja jest poniżej.
Przy małej pamięci VM można przed buildem ustawić:

```bash
export MAVEN_OPTS='-Xmx384m'
```

## Lokalny HTTPS i start

Ciasteczka sesji i CSRF wymagają HTTPS (Secure i prefiks __Host-).
Spring obsłuży TLS bez dodatkowego proxy. Jednorazowo utwórz certyfikat
lokalny narzędziem JDK; keytool zapyta o własne hasło magazynu:

```bash
mkdir -p secrets
keytool -genkeypair -alias localhost -keyalg RSA -keysize 2048 -validity 365 -storetype PKCS12 -keystore secrets/localhost.p12 -dname 'CN=localhost' -ext 'SAN=dns:localhost,ip:127.0.0.1'
```

Nie nadpisuj istniejącego magazynu przy kolejnych uruchomieniach.
Katalog secrets jest ignorowany przez Git. Następnie w Bash ustaw konfigurację:

```bash
export SPRING_DATASOURCE_URL='jdbc:postgresql://localhost:5432/nawyki_local'
export SPRING_DATASOURCE_USERNAME='nawyki_local'
read -rsp 'Haslo PostgreSQL: ' SPRING_DATASOURCE_PASSWORD
echo
export SPRING_DATASOURCE_PASSWORD
export APP_ALLOWED_ORIGIN='https://localhost:8443'
export SERVER_ADDRESS='127.0.0.1'
export SERVER_PORT='8443'
export SERVER_SSL_ENABLED='true'
export SERVER_SSL_KEY_STORE='file:./secrets/localhost.p12'
export SERVER_SSL_KEY_STORE_TYPE='PKCS12'
export SERVER_SSL_KEY_ALIAS='localhost'
read -rsp 'Haslo magazynu TLS: ' SERVER_SSL_KEY_STORE_PASSWORD
echo
export SERVER_SSL_KEY_STORE_PASSWORD
java -Xmx384m -jar target/nawyki-0.1.0-SNAPSHOT.jar
```

Otwórz https://localhost:8443 w przeglądarce na tej samej maszynie.
Dla własnego certyfikatu zaakceptuj wyjątek wyłącznie dla tego lokalnego adresu.
Używaj dokładnie localhost, zgodnie z APP_ALLOWED_ORIGIN. Nie wyłączaj CSRF.
Flyway automatycznie wykona migracje na pustej bazie; kolejne uruchomienia zachowują dane.
Frontend jest serwowany przez Spring: nie uruchamiaj npm run dev.
Zatrzymanie: Ctrl+C. Ponowny start wymaga tej samej konfiguracji; po zamknięciu terminala
trzeba ponownie ustawić zmienne i hasła. Hasła nie są zapisane w repozytorium.

## Pełne testy na osobnej bazie

Zatrzymaj aplikację. W tym samym terminalu, w katalogu źródeł, wykonaj:

```bash
unset SERVER_ADDRESS SERVER_PORT SERVER_SSL_ENABLED SERVER_SSL_KEY_STORE
unset SERVER_SSL_KEY_STORE_TYPE SERVER_SSL_KEY_ALIAS SERVER_SSL_KEY_STORE_PASSWORD
unset APP_ALLOWED_ORIGIN
export SPRING_DATASOURCE_URL='jdbc:postgresql://localhost:5432/nawyki_test'
cd frontend
npm test
cd ..
./mvnw -B -ntp verify
```

Zachowaj ustawione SPRING_DATASOURCE_USERNAME i SPRING_DATASOURCE_PASSWORD.
Nigdy nie uruchamiaj testów na bazie aplikacji lub produkcji.
Raporty: target/surefire-reports, target/failsafe-reports,
target/site/jacoco/index.html. Gate wymaga co najmniej 70% linii pakietu domain.
Przed ponownym startem aplikacji przywróć ustawienia z sekcji startu,
w szczególności URL bazy nawyki_local.

## Próba ręczna

Utwórz lokalne konto, zachowaj lokalny klucz, dodaj nawyk i wykonanie oraz trening.
Sprawdź drugą kartę (SSE), zatrzymaj i uruchom aplikację, po czym sprawdź zachowanie danych.
To nowe konto w lokalnej bazie; dane i klucze z serwisu publicznego nie są kopiowane.
