# Architektura i decyzje

## Granice

```mermaid
flowchart LR
    Browser[React w przeglądarce] -->|REST JSON| HTTP[Spring MVC i zabezpieczenia]
    HTTP -->|SSE| Browser
    HTTP --> App[Usługi kont i raportów]
    HTTP --> Store[Repozytoria JDBC]
    HTTP --> Domain[Czysty rdzeń Java]
    HTTP --> Clock[Clock]
    App --> Domain
    App --> Store
    Store --> Domain
    Store --> PG[(PostgreSQL)]
    App -->|SQL kont i sesji| PG
```

Strzałki między modułami wskazują zależności i wywołania. HTTP, application,
persistence i domain to pakiety jednego procesu Java. Proste operacje tras
wywołują repozytoria bezpośrednio; AccountService również wykonuje SQL.
Rdzeń otrzymuje dane i daty jako wartości. Nie zależy od Springa, HTTP, bazy ani zegara.
Interfejs nie łączy się bezpośrednio z PostgreSQL.

## Moduły

- domain: typy nawyków, harmonogramów, wykonań, treningów, Result i błędów; czyste walidatory i obliczenia.
- application: koordynacja odczytów, obliczeń, transakcji, zegara i współbieżności.
- http: funkcyjne trasy MVC, JSON, filtry, odwzorowanie błędów, SSE.
- persistence: SQL, mapowanie wierszy na niemutowalne rekordy i transakcje JDBC.
- frontend: React/JSX/CSS, formularze, stan widoków i subskrypcje.

Pakiety obsługują konta, nawyki, treningi, serie, raporty i SSE. Model jest wspólny dla uruchomienia lokalnego i serwerowego.

## Przechowywane dane

Konta korzystają z tabel account, access_key_verifier i account_session. Zasoby dziennika mają właściciela; odczyty, zapisy, raporty i SSE zawsze stosują zakres konta z uwierzytelnionej sesji. Szczegóły: authentication.md. Docelowy adres: https://nawyki.intmain.cc.

Zaimplementowane tabele: account, access_key_verifier, account_session, auth_rate_bucket, habit (dni harmonogramu jako integer[]) i habit_completion oraz workout, workout_exercise, workout_set. Obce klucze, kolejność ćwiczeń/serii oraz UNIQUE(habit_id, completion_date). Schemat i ograniczenia są zdefiniowane w migracjach V1-V3. Option/Optional mapujemy na SQL NULL wyłącznie na granicy, nie wpuszczając null do rdzenia.

Trening i jego dzieci zapisujemy w jednej transakcji JDBC. Każda operacja współbieżna korzysta z własnych zasobów; nie przekazujemy wspólnego Connection między zadaniami. Publikacja zmiany do SSE następuje po zatwierdzeniu transakcji. Po ponownym połączeniu klient odświeża stan z REST, aby nie polegać na niezawodności ulotnych zdarzeń.

## Decyzje

| Decyzja | Powód / koszt |
|---|---|
| Java 21 | Zgodność z nauką na zajęciach; brak przewagi znajomości innych rozważanych języków. |
| MVC zamiast WebFlux | Zwykły model żądanie–odpowiedź; dwa SSE realizują potrzebne strumieniowanie. |
| JDBC zamiast R2DBC/JPA | Jawny SQL, prostsza nauka transakcji; nie potrzebujemy reaktywnego dostępu ani ORM. |
| PostgreSQL | Świadomy cel dalszej nauki, akceptacja konfiguracji serwera bazy. |
| Własny niewielki Result bez Vavr | Widoczny model funkcyjny w czystej Javie; nie budujemy ogólnej biblioteki funkcyjnej. |
| React w JavaScript | Nauka szeroko stosowanego interfejsu komponentowego; dodatkowy proces budowania. |
| Jeden VPS i zbudowany React w Springu | Jeden provider, adres i proces aplikacji; administracja VPS pozostaje naszą odpowiedzialnością. |

## Współbieżność

Zaimplementowano (ReportService i ParallelReport; szczegóły w statistics.md): niezależne podsumowanie nawyków i podsumowanie treningów uruchamiane współbieżnie, następnie składane w raport. Jawny executor, ograniczona liczba zadań, niemutowalne wejścia i wyniki, obsługa błędów i zamykanie zasobów. Raport używa ograniczonej puli czterech wątków platformowych. Test z CyclicBarrier potwierdza jednoczesne wykonanie; wątki wirtualne są użyte osobno do obsługi SSE.

## Transakcje nawyków

Zapis/cofnięcie wykonania i archiwizacja blokują wiersz nawyku SELECT ... FOR UPDATE z zakresem account_id. Po blokadzie ponownie odczytujemy niemutowalny rekord i sprawdzamy reguły. Unikalny klucz (habit_id, completion_date) oraz INSERT ... ON CONFLICT DO NOTHING zapewniają idempotencję także przy równoczesnych żądaniach. Złożony klucz obcy (account_id, habit_id) dodatkowo pilnuje właściciela wykonania. Nie zmieniamy harmonogramu po utworzeniu. Eksport i plan dnia są bieżącymi odczytami, bez gwarancji spójnego snapshotu wielu zapytań przy równoczesnej edycji.

## Minimalny dziennik treningów

WorkoutRules zawiera czyste niemutowalne rekordy i walidację kumulującą błędy. Ciężar to Optional<BigDecimal>; brak ciężaru mapuje się na SQL NULL wyłącznie w adapterze JDBC. V3 dodaje workout, workout_exercise i workout_set, z pozycjami zachowującymi kolejność oraz kaskadowymi kluczami obcymi.

WorkoutRepository.create/replace zapisują całą hierarchię w TransactionTemplate. Edycja blokuje właścicielski wiersz SELECT ... FOR UPDATE, aktualizuje datę, zastępuje ćwiczenia/serie i zatwierdza razem. Błąd dowolnej serii wycofuje również wcześniej zapisane ćwiczenia i zmianę daty. Odczyt szczegółów i eksport blokują nadrzędne wiersze FOR SHARE na czas pobrania dzieci, aby nie mieszać dwóch wersji treningu podczas edycji. Odczyt listy jest pojedynczym zapytaniem SQL. Wygrywa ostatnia zakończona edycja; wersjonowanie konfliktów nie jest zaimplementowane.

Treningi mają odrębną zakładkę React. Formularz utrzymuje wpis po błędzie i ostrzega przed porzuceniem niezapisanych zmian. Usunięcie wpisu wymaga potwierdzenia. Brak powiązania rekordów treningu z rekordami nawyków, nowych bibliotek i usług.

## Synchronizacja między kartami

Dwa SSE, publikacja po commit, okresowe sprawdzanie sesji, bounded registry i wątki wirtualne są zaimplementowane w JournalChanges/JournalStreams. Rejestr jest lokalny dla jednej instancji; nie gwarantuje replay zdarzeń. React odbudowuje stan przez REST po każdym ready, zachowując niezapisane formularze. Szczegóły: sse.md.
