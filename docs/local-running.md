# Lokalne budowanie i uruchamianie w Linuksie

Te same źródła służą do lokalnego budowania i automatycznego wdrażania.
GitHub Actions buduje i testuje obraz, a VPS pobiera gotowe wydania.
Uruchomienie lokalne nie wymaga GitHuba, Dockera, Cloudflare ani Caddy.
Poniższa procedura jest przygotowana do weryfikacji na Kali/Debian;
pełne przejście na VM pozostaje do potwierdzenia.

## Wymagania i źródła

JDK 21 (java, javac, keytool), Node.js 24 z npm, PostgreSQL 18,
klient psql, unzip i dostęp do internetu przy pobieraniu zależności.
Maven Wrapper pobierze Maven 3.9.11. Nie trzeba instalować Mavena ani Gita.
Wersje sprawdzisz przez java -version, javac -version, node --version,
npm --version i psql --version. Ustaw JAVA_HOME na JDK 21, jeśli wskazuje inną wersję.

Pobierz Code -> Download ZIP z https://github.com/sirdobro/nawyki.
Rozpakuj archiwum i przejdź do katalogu zawierającego pom.xml:

```bash
unzip nawyki-main.zip
cd nawyki-main
chmod +x mvnw
```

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
