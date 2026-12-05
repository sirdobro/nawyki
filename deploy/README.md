# Środowisko serwerowe

Pełna instalacja korzysta z dwóch plików: compose.yaml definiuje PostgreSQL
i Caddy, a compose.app.yaml dodaje aplikację Spring Boot ze zbudowanym Reactem.
Aktywnym wariantem proxy jest Caddyfile.app. Pliki bootstrap i https-placeholder
zachowano jako historyczne etapy przygotowania hostingu.

Na VPS konfiguracja znajduje się w /opt/nawyki. Plik .env zawiera przypięte obrazy
bazy i proxy; release.env wskazuje obraz aplikacji i commit. Sekrety pozostają
w lokalnym katalogu secrets, poza repozytorium i obrazem aplikacji.
Compose montuje je jako pliki; nie jest to osobny szyfrowany magazyn sekretów.
Przy tworzeniu nowego środowiska należy przygotować pliki db_admin_password,
db_app_password i app_runtime_password zgodnie z odwołaniami w Compose.
Rola nawyki jest tworzona przez postgres-init.sh tylko podczas pierwszej inicjalizacji.
Hasło runtime musi odpowiadać hasłu tej roli. Prawa plików muszą pozwalać odczytać je
wyłącznie administratorowi i właściwemu UID kontenera (app: 10001, postgres zgodnie z obrazem).

Hasła administracyjne i aplikacyjne są różne. Konto nawyki może zarządzać swoją bazą i schematem, lecz nie jest superuserem PostgreSQL i nie tworzy innych baz ani ról. PostgreSQL nie publikuje żadnego portu hosta; działa na wewnętrznej sieci Compose. Aplikacja jest dołączona do wewnętrznej sieci bazy i do sieci proxy.

Administrator używa sudo docker compose z katalogu /opt/nawyki. Nie dodajemy kont do grupy docker, ponieważ daje ona dostęp porównywalny z rootem. Wdrożenie wykonuje ograniczony skrypt uruchamiany przez systemd; konto deploy nie otrzymało dostępu SSH.

## Utrzymanie

- sudo docker compose ps: stan usług; sudo docker compose logs --tail=50: logi bez wypisywania sekretów.
- Nie uruchamiać down -v; usuwa wolumeny, w tym dane bazy.
- Skrypt postgres-init.sh działa wyłącznie przy pierwszym tworzeniu wolumenu. Zmiana pliku hasła nie zmienia automatycznie hasła istniejącej roli.
- Major PostgreSQL nie zmieniać przez prostą podmianę tagu; wymaga świadomej migracji. Digesty aktualizować po przeglądzie i sprawdzeniu obrazów.
- Logi kontenerów są ograniczone do 3 plików po 10 MB na usługę.
- Dla MVP korzystamy z istniejących kopii OVH; nie instalujemy harmonogramu eksportów, dodatkowej usługi backupu ani monitoringu.

## Warianty uruchomienia

Instrukcja bez kontenerów: [docs/local-running.md](../docs/local-running.md).
Do uruchomienia na serwerze potrzebny jest obraz wskazany w release.env,
sekrety bazy, adres DNS i konfiguracja Caddy. Node, Maven i JDK na hoście
nie są potrzebne, jeśli aplikacja jest uruchamiana z gotowego obrazu.

## Wdrożenie aplikacji przez pobieranie wydań

Zatwierdzono pobieranie wydań przez VPS zamiast SSH z GitHub Actions. Serwer używa root-owned /usr/local/sbin/nawyki-pull-release i /usr/local/sbin/nawyki-deploy, usługi nawyki-update.service i timera nawyki-update.timer. Nie utworzono sekretu GitHub z kluczem SSH; konto deploy pozostaje zablokowane bez dostępu.

Actions po przejściu testów publikuje deploy-<pełny SHA> z nawyki-image.tar.gz i nawyki-image.sha256. Puller sprawdza znaną ścieżkę repozytorium, format SHA, rozmiar i sumę archiwum. Suma wykrywa uszkodzenie, nie jest niezależnym podpisem: uprawnienia do publikacji w repozytorium pozostają granicą zaufania.

compose.app.yaml dodaje aplikację jako UID/GID 10001 z read-only root, tmpfs /tmp, bez capabilities, bez portów hosta i z limitem 512 MB. Sekret spring.datasource.password pochodzi z osobnego pliku serwerowego należącego do 10001:10001. Caddy proxy wskazuje app:8080 i wyłącza buforowanie SSE. Niepowodzenie kontroli gotowości powoduje wycofanie obrazu do poprzedniego wydania, jeśli istnieje. Nie cofamy automatycznie migracji bazy; nowe SQL muszą być kompatybilne z planem powrotu.

Polecenia administratora: sudo systemctl start nawyki-update.service (sprawdź teraz), sudo journalctl -u nawyki-update.service -n 50 --no-pager (wynik), sudo systemctl stop nawyki-update.timer (wstrzymaj automatyczne sprawdzanie). Z katalogu /opt/nawyki używać obu --env-file .env i --env-file release.env oraz -f compose.yaml -f compose.app.yaml do obsługi pełnej aplikacji.

+
+Pełny zestaw kontenerów uruchamia się z katalogu /opt/nawyki, po przygotowaniu
+sekretów, obu plików środowiska, obrazu aplikacji i aktywnego Caddyfile:
+
+```bash
+sudo docker compose --env-file .env --env-file release.env -f compose.yaml -f compose.app.yaml up -d --wait --wait-timeout 150
+```
+
+Nie uruchamiaj samych plików Compose z pustymi sekretami ani nie używaj bazy
+wdrożonej aplikacji do testów integracyjnych.
+