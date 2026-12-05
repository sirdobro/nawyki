# Realizacja wymagań zajęć

Podstawa: prywatna instrukcja lab-script-pl.pdf, punkty 5 i 7.2, oraz szablon dokumentacji.
Materiały źródłowe zajęć nie są publikowane w repozytorium. Temat 15 obejmuje
nawyki z trzema harmonogramami, wykonania, serie, treningi oraz raporty tygodnia i miesiąca.

| Nr | Wymaganie | Realizacja i dowód | Stan |
|---|---|---|---|
| 1 | Niemutowalny model dziedziny | domain: rekordy, Schedule, Result, Optional i kopie kolekcji | Zrealizowane |
| 2 | Czysta logika, efekty w powłoce | HabitRules, WorkoutRules, HabitProgress; daty przekazywane w parametrach | Zrealizowane |
| 3 | Błędy jako wartości i kumulacja | Result.Invalid i walidatory; testy kilku błędów jednocześnie | Zrealizowane |
| 4 | Min. 8 tras REST JSON, składanie funkcji | 28 tras JSON; RouterFunction i filtry; docs/api.md | Zrealizowane |
| 5 | Baza i transakcje | PostgreSQL/JDBC; atomowe zapisy kont i treningów; testy rollback | Zrealizowane |
| 6 | Min. 2 endpointy strumieniowe | /api/events/habits i /api/events/workouts; JournalStreamsIT | Zrealizowane |
| 7 | Operacja współbieżna bez wspólnego mutowalnego wyniku | ReportService/ParallelReport; test z CyclicBarrier; osobne połączenia i odczyty | Zrealizowane |
| 8 | Testy jednostkowe, min. 3 właściwości, integracja API, min. 70% linii rdzenia | 64 testy Java, w tym 5 właściwości i 32 integracyjne; domain 121/121 linii | Zrealizowane |
| 9 | Instrukcja budowania, uruchamiania i testów | README, docs/local-running.md, scripts/, deploy/README.md | Zrealizowane |

## Dowody

GitHub Actions 47406123069 dla 343e9aa: verify i publish success,
64 testy Java bez niepowodzeń, błędów i pominięć. Pokrycie domain:
121/121 linii (100%) i 137/142 gałęzi (96,48%).
Zachowany raport: [evidence/README.md](evidence/README.md).
Osobno wykonano 11 testów JavaScript i 4 pomocnicze testy diagnostyki instalatora.
Autor 04-12-2026 potwierdził lokalny build, HTTPS, testy Java/JS,
trwałość danych po restarcie i ręczną synchronizację widoków.

## Oddanie

Wymagane są źródła w ZIP i dokumentacja w jednym PDF około 10-20 stron.
PDF według szablonu obejmuje stronę tytułową, tabelę realizacji, udział autora,
cel i użytkowników, historyjki, technologie, architekturę, projekt funkcyjny,
API, bazę/transakcje, testy/pokrycie, uruchamianie, decyzje/ograniczenia i użycie AI.
Termin wynika z zadania Teams. Nazewnictwa dla projektu indywidualnego nie należy
zastępować wymyślonym numerem zespołu.

## Użycie AI

Codex pomagał analizować wymagania i alternatywy, generował i iteracyjnie zmieniał
kod wszystkich głównych części, testy, SQL, konfigurację wdrożenia i dokumentację.
Zakres obejmuje src/main/java, src/main/resources/db/migration, frontend/src,
src/test/java, scripts, deploy, workflow oraz opisy w README i docs.
Autor wybierał zakres i rozwiązania, przygotowywał dostęp do środowisk,
wykonywał testy ręczne i akceptował wersje. Szczegółowy opis znajduje się w R13 PDF.
