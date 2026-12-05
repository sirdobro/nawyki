# Nawyki

Projekt semestralny na przedmiot „Programowanie aplikacji internetowych w językach funkcyjnych”. Aplikacja pomaga planować nawyki, oznaczać ich wykonanie i śledzić postęp. Zawiera też minimalny dziennik treningu siłowego wymagany przez opis tematu 15.

## Stan projektu

Ukończono funkcje tematu 15: trzy harmonogramy nawyków, wykonania i historię,
serie, raporty tygodnia i miesiąca oraz minimalny dziennik treningów z ćwiczeniami
i seriami. Dostęp jest oparty na losowym kluczu, bez e-maila i hasła. Konta mają
oddzielne dane; dostępne są eksport, rotacja klucza i usunięcie konta.
Dwa strumienie SSE synchronizują widoki tego samego konta.

Potwierdzono 64 testy Java (w tym 5 właściwości), 11 testów JavaScript
i 4 pomocnicze testy diagnostyki instalatora w CI. Pokrycie rdzenia:
121/121 linii (100%) i 137/142 gałęzi (96,48%). Szczegóły i źródła:
[weryfikacja](docs/verification.md) i [zachowane wyniki](docs/evidence/README.md).
Autor potwierdził lokalny build, HTTPS, zapis i trwałość danych po restarcie
oraz synchronizację w Firefoksie na Kali 04-12-2026.

Repozytorium zawiera kod i instrukcje. Dokumentacja zaliczeniowa PDF oraz końcowa
paczka źródeł są osobnymi plikami do oddania; ich przygotowanie nie jest warunkiem
lokalnego uruchomienia aplikacji.

## Ustalony stack

- Java 21, Spring Boot i Spring MVC z funkcyjnymi trasami.
- PostgreSQL oraz JDBC ze wsparciem Springa; jawny SQL.
- React, JavaScript, JSX i CSS; Vite jako narzędzie budowania interfejsu.
- Maven Wrapper do budowania części Java.
- Czysty rdzeń w Javie: rekordy, typy sealed, niemutowalne kolekcje, Optional i własny Result.
- SSE dla dwóch strumieni zmian. Bez WebFlux, Reactor, R2DBC, Vavr, Hibernate/JPA i Next.js.

Wersje: Spring Boot 3.5.16, Flyway 11.20.3, Maven 3.9.11, React 19.3.1, Vite 8.3.5, Node 24, QuickTheories 0.26 i JaCoCo 0.8.14. Obrazy kontenerów i Actions przypięto do digestów/SHA. package-lock.json utrwala zależności frontendu.

## Dokumenty

- [Narzędzia i ich proste wyjaśnienie](docs/tools.md)
- [Zakres i reguły produktu](docs/product.md)
- [Synchronizacja SSE i scenariusze ręcznej weryfikacji](docs/sse.md)
- [Architektura i decyzje](docs/architecture.md)
- [Opis API](docs/api.md)
- [Realizacja wymagań zajęć](docs/course-requirements.md)
- [Rozwój i wdrażanie](docs/development.md)
- [Konta bez e-maila i hasła](docs/authentication.md)
- [Konfiguracja VPS i Cloudflare](docs/hosting-setup.md)
- [Rejestr zabezpieczeń VPS i dalsze kroki](docs/vps-security.md)
- [Zainstalowane środowisko serwerowe](docs/runtime-installation.md)
- [Pliki Docker Compose](deploy/README.md)
- [Bezpieczeństwo](SECURITY.md)
- [Instrukcje dla agentów](AGENTS.md)

## Uruchomienie lokalne z ZIP

W GitHub wybierz **Code -> Download ZIP**, rozpakuj źródła i postępuj według
[instrukcji dla Linuksa](docs/local-running.md). Zawiera ona konfigurację lokalnego
PostgreSQL, build React/JAR, lokalny HTTPS oraz testy na oddzielnej bazie.
Po przygotowaniu narzędzi wystarczą `bash scripts/setup-local.sh` i
`bash scripts/start-local.sh`. Nie wymaga CI/CD ani usług hostingowych. Te same źródła nadal buduje GitHub Actions,
a VPS automatycznie pobiera gotowe obrazy z wydań.

## Budowanie i testy

Wymagania: JDK 21, Node 24 z npm; do testów także osobna baza PostgreSQL. Na serwerze produkcyjnym wystarcza Docker/Compose; narzędzia budowania działają w GitHub Actions.

```sh
cd frontend
npm ci
npm test
npm run build
cd ..
mkdir -p src/main/resources/static
cp -R frontend/dist/. src/main/resources/static/
# Ustaw SPRING_DATASOURCE_URL, SPRING_DATASOURCE_USERNAME i SPRING_DATASOURCE_PASSWORD
# na osobną bazę TESTOWĄ, nigdy bazę wdrożonej aplikacji.
./mvnw -B -ntp verify
```

Windows: użyj mvnw.cmd zamiast ./mvnw i odpowiedników kopiowania plików. Raporty: target/surefire-reports, target/failsafe-reports i target/site/jacoco. Weryfikacja wymaga dostępnej bazy; testy integracyjne nie są pomijane.

Budowanie obrazu: docker build -t nawyki-app:local . Uruchomienie serwerowe opisano w deploy/README.md. Ustawienia bazy są wymagane; brak konfiguracji powoduje błąd startu zamiast cichego uruchomienia z inną bazą.

## Publikacja

Workflow Verify and deploy sprawdza PR i main. Po poprawnej weryfikacji aktualnego main buduje obraz i publikuje publiczne wydanie deploy-<SHA> z archiwum obrazu i SHA-256. VPS sprawdza nowe wydania co około trzy minuty i wdraża dopiero po weryfikacji sumy i gotowości aplikacji. Nie przekazujemy prywatnego klucza SSH do GitHub; workflow używa tylko krótkotrwałego GITHUB_TOKEN do publikacji wydania.

Produkcja: https://nawyki.intmain.cc. Publikacja wydania nie jest jeszcze dowodem jego wdrożenia: aktualny commit sprawdzaj w /api/status. Bez sekretów, danych kont i bazy w obrazach ani repozytorium.

## Oddanie

Do oddania wymagane są dwa pliki: ZIP ze źródłami oraz PDF około 10-20 stron,
zgodnie z instrukcją zajęć. ZIP ma zawierać kod, konfigurację i instrukcje,
bez .git, target, node_modules, skompilowanych plików, zależności, sekretów i danych bazy.
GitHub **Code -> Download ZIP** udostępnia śledzone źródła, a nie obraz serwera.
Wersja z katalogu roboczego nie jest automatycznie paczką do oddania:
archiwum należy przygotować z zatwierdzonego stanu i sprawdzić jego zawartość.
Termin z Teams oraz nazewnictwo plików dla projektu indywidualnego należy
sprawdzić przed przekazaniem; nie wymaga to zmiany kodu.
Prywatne materiały zajęć i dokumentacja z danymi autora pozostają poza publicznym repozytorium.
