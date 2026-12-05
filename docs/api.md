# Opis API

API służy do komunikacji interfejsu użytkownika z częścią serwerową aplikacji. Udostępnia 28 endpointów zwracających JSON oraz dwa endpointy przesyłające powiadomienia SSE. Adres każdego endpointu powstaje przez dodanie ścieżki z tabeli do adresu aplikacji, np. https://localhost:8443. Definicje tras znajdują się w klasach JournalRoutes, WorkoutRoutes, ReportRoutes, FoundationRoutes i JournalStreams.

Większość operacji wymaga zalogowania. Klient przesyła wtedy ciasteczko sesji o nazwie __Host-nawyki-session. Bez logowania dostępne są informacje o stanie aplikacji (/api/health/* i /api/status), pobranie tokenu CSRF (/api/auth/csrf), sprawdzenie stanu logowania (/api/auth/me), utworzenie konta i logowanie. Wszystkie operacje dotyczą wyłącznie danych bieżącego konta. Próba odczytu lub zmiany cudzego zasobu kończy się takim samym kodem 404 jak próba dostępu do zasobu nieistniejącego.

Żądania zmieniające dane wymagają dodatkowo tokenu CSRF, także przy tworzeniu konta i logowaniu. Token oraz nazwę nagłówka, w którym należy go przesłać, zwraca GET /api/auth/csrf. Klient musi również zachować ciasteczko otrzymane w tej odpowiedzi. Brak ważnej sesji przy operacji chronionej powoduje odpowiedź 401. Niepoprawny token CSRF lub niedozwolony adres źródłowy w nagłówku Origin powoduje odpowiedź 403. Są to wspólne zasady, dlatego kodów 401 i 403 wynikających z tych zabezpieczeń nie powtarzano w każdym wierszu tabeli.

W tabeli określono dane wejściowe, wynik i przewidziane kody odpowiedzi. Parametry id oraz date zapisane w nawiasach klamrowych są częścią ścieżki; pozostałe parametry GET przekazuje się w adresie po znaku ?. Identyfikatory mają format UUID, a daty format YYYY-MM-DD. Daty w interfejsie są wyświetlane w polskiej kolejności. Bieżący dzień aplikacja ustala w strefie czasowej Europe/Warsaw.

| Metoda | Ścieżka | Żądanie | Odpowiedź | Kody odpowiedzi |
|---|---|---|---|---|
| GET | /api/health/live | Nie wymaga parametrów. | JSON: status równy UP. | 200 |
| GET | /api/health/ready | Nie wymaga parametrów. | JSON: status UP lub DOWN; sprawdzenie dostępu do bazy. | 200, 503 |
| GET | /api/status | Nie wymaga parametrów. | JSON z etapem aplikacji (stage), wersją (release) i informacją accountCreationEnabled. | 200 |
| GET | /api/auth/csrf | Nie wymaga parametrów. | JSON z tokenem (token), nazwą nagłówka (headerName) oraz ciasteczko CSRF. | 200 |
| GET | /api/auth/me | Nie wymaga parametrów. | JSON z authenticated; po zalogowaniu także accountId, today i timeZone. | 200 |
| POST | /api/accounts | Nie wymaga treści żądania. | JSON z accountId i accessKey oraz ciasteczko nowej sesji. | 201, 409, 429 |
| POST | /api/auth/login | JSON: accessKey; opcjonalnie confirmSwitch. | JSON z accountId oraz ciasteczko nowej sesji. | 200, 400, 401, 409, 429 |
| POST | /api/auth/logout | Nie wymaga treści żądania. | JSON: signedOut=true; unieważnienie bieżącej sesji. | 200 |
| POST | /api/auth/logout-all | Nie wymaga treści żądania. | JSON: signedOut=true; unieważnienie wszystkich sesji konta. | 200 |
| POST | /api/auth/rotate | JSON: accessKey z obecnym kluczem. | JSON z nowym accessKey oraz ciasteczko nowej sesji. | 200, 400, 401, 429 |
| DELETE | /api/account | JSON: accessKey z obecnym kluczem. | JSON: signedOut=true; konto i jego dane zostają usunięte. | 200, 400, 401, 429 |
| GET | /api/account/export | Nie wymaga parametrów. | Plik JSON: formatVersion=2, timeZone oraz nawyki, wykonania i treningi. | 200 |
| GET | /api/habits | Nie wymaga parametrów. | JSON z tablicą habits obejmującą własne nawyki aktywne i archiwalne. | 200 |
| POST | /api/habits | JSON z danymi nawyku; opis poniżej tabeli. | JSON z danymi utworzonego nawyku, w tym id. | 201, 400, 422 |
| GET | /api/habits/{id} | Identyfikator nawyku w ścieżce. | JSON z danymi wskazanego nawyku. | 200, 400, 404 |
| PATCH | /api/habits/{id} | Identyfikator w ścieżce; JSON z nową nazwą name. | JSON: saved=true. | 200, 400, 404, 422 |
| POST | /api/habits/{id}/archive | Identyfikator w ścieżce; bez treści żądania. | JSON: archived=true. | 200, 400, 404 |
| GET | /api/habits/{id}/completions | Identyfikator w ścieżce; opcjonalne parametry from i to. | JSON z tablicą dat wykonania dates. | 200, 400, 404, 422 |
| GET | /api/habits/{id}/progress | Identyfikator nawyku w ścieżce. | JSON z postępem i seriami nawyku; struktura opisana poniżej. | 200, 400, 404 |
| PUT | /api/habits/{id}/completions/{date} | Identyfikator i data w ścieżce; bez treści żądania. | JSON: completed=true oraz wskazana date. | 200, 400, 404, 422 |
| DELETE | /api/habits/{id}/completions/{date} | Identyfikator i data w ścieżce; bez treści żądania. | JSON: completed=false oraz wskazana date. | 200, 400, 404, 422 |
| GET | /api/today | Opcjonalny parametr adresu date. | JSON z datą planu, dzisiejszą datą oraz tablicą habits z informacją o wykonaniu i celu tygodniowym. | 200, 400, 422 |
| GET | /api/workouts | Opcjonalne parametry adresu from i to. | JSON z tablicą workouts; wpis zawiera id, date, exerciseNames i setCount. | 200, 400, 422 |
| POST | /api/workouts | JSON z danymi treningu; opis poniżej tabeli. | JSON z zapisanym treningiem i jego id. | 201, 400, 422 |
| GET | /api/workouts/{id} | Identyfikator treningu w ścieżce. | JSON z datą, ćwiczeniami i seriami treningu. | 200, 400, 404 |
| PUT | /api/workouts/{id} | Identyfikator w ścieżce; JSON z całym treningiem. | JSON z pełnymi danymi treningu po aktualizacji. | 200, 400, 404, 422 |
| DELETE | /api/workouts/{id} | Identyfikator w ścieżce; bez treści żądania. | JSON: deleted=true; brak wpisu powoduje 404. | 200, 400, 404 |
| GET | /api/reports | Opcjonalne parametry adresu period (week lub month) i date. | JSON z granicami raportu, today, timeZone, podsumowaniami habits i liczbą treningów workoutCount. | 200, 400, 422, 503 |
| GET | /api/events/habits | Subskrypcja SSE; wymaga sesji. | Strumień powiadomień o zmianach nawyków i wykonań. | 200, 429 |
| GET | /api/events/workouts | Subskrypcja SSE; wymaga sesji. | Strumień powiadomień o zmianach treningów. | 200, 429 |

Dane nawyku. Przy tworzeniu nawyku klient przesyła nazwę w polu name, datę rozpoczęcia w startDate oraz rodzaj harmonogramu w scheduleType. Dozwolone wartości to DAILY (codziennie), SELECTED_DAYS (wybrane dni tygodnia) i WEEKLY_GOAL (cel tygodniowy). Harmonogram SELECTED_DAYS wymaga tablicy days z numerami dni od 1 do 7, gdzie 1 oznacza poniedziałek. Harmonogram WEEKLY_GOAL wymaga pola weeklyTarget z liczbą dni od 1 do 7.

Nazwa nawyku musi mieć od 1 do 100 znaków po usunięciu spacji z początku i końca. Data rozpoczęcia nie może być późniejsza niż dzisiaj. Odpowiedź zawiera identyfikator id oraz pola name, scheduleType, days, weeklyTarget, startDate i archivedOn. Pusty tekst w archivedOn oznacza, że nawyk nie jest zarchiwizowany. Aktualizacja metodą PATCH pozwala zmienić nazwę; nie zmienia harmonogramu.

Wybór zakresu historii. Parametr from określa pierwszy dzień, a to ostatni dzień pobieranej historii. Wynik uwzględnia oba te dni. Zakres nie może być dłuższy niż pięć lat. Jeżeli klient nie poda dat, historia nawyku obejmuje okres od dnia przypadającego miesiąc przed dzisiejszą datą do dzisiaj. Lista treningów domyślnie obejmuje okres od początku bieżącego miesiąca do dzisiaj. Endpoint /api/today bez parametru date zwraca plan na dzisiaj.

Wybór okresu podsumowania. Endpoint /api/reports przyjmuje parametr period o wartości week lub month oraz parametr date wskazujący dzień należący do wybranego okresu. Wartość week oznacza tydzień od poniedziałku do niedzieli, a month miesiąc kalendarzowy. Bez parametrów zwracany jest raport bieżącego tygodnia. Tego zakresu raportu nie należy utożsamiać z tygodniem konkretnego nawyku: cel tygodniowy jest rozliczany w kolejnych okresach po siedem dni od daty rozpoczęcia nawyku.

Wyniki obliczeń nawyku. Obiekt progress zawiera liczbę wykonań completed, liczbę zaplanowanych dni scheduled, listę okresów periods oraz dane serii streak. Każdy okres ma daty from i to, liczbę wykonań completed, cel target i status. Status MET oznacza osiągnięcie celu, MISSED zakończony okres bez osiągnięcia celu, IN_PROGRESS okres nadal trwający, a PARTIAL niepełny okres zakończony przez archiwizację nawyku, w którym cel nie został osiągnięty.

W obiekcie streak pole current oznacza bieżącą serię, a best najlepszą serię. Pole unit określa jednostkę: OCCURRENCES dla kolejnych wykonań zgodnych z harmonogramem albo WEEKS dla kolejnych osiągniętych celów tygodniowych. Pole archived informuje o archiwizacji nawyku. Serie są obliczane z całej historii do dzisiaj lub do zakończenia aktywności nawyku; zmiana okresu raportu nie ogranicza historii użytej do ich obliczenia.

Liczba completed w raporcie obejmuje tylko wykonania z wybranego zakresu dat. Dla celu tygodniowego lista periods przedstawia jednak całe siedmiodniowe okresy nawyku, które przynajmniej częściowo przypadają na zakres raportu. Pole target w każdym z nich określa wymagany cel. Dla takiego nawyku scheduled ma wartość 0 i nie służy do obliczania procentu realizacji. Endpoint /api/habits/{id}/progress pokazuje postęp dla dzisiejszego dnia lub obejmującego go okresu tygodniowego oraz serię obliczoną z całej historii.

Dane treningu. Utworzenie i aktualizacja treningu przyjmują obiekt JSON z datą date oraz tablicą ćwiczeń exercises. Każde ćwiczenie ma nazwę name i tablicę serii sets. Seria zawiera liczbę powtórzeń repetitions i opcjonalny ciężar weightKg. Odpowiedź ma tę samą strukturę uzupełnioną o identyfikator treningu id. Kolejność ćwiczeń i serii jest zachowywana.

Trening musi zawierać od 1 do 30 ćwiczeń, a każde ćwiczenie od 1 do 30 serii. Nazwa ćwiczenia może mieć od 1 do 100 znaków. Liczba powtórzeń musi być całkowita i mieścić się w zakresie 1-10000. Ciężar może wynosić od 0 do 9999,999 kg i mieć najwyżej trzy miejsca po przecinku. Pominięcie pola weightKg, pusty tekst lub wartość null oznaczają brak zapisu ciężaru; zero oznacza zapisany ciężar 0 kg. Powtórzenia i ciężar można przesłać jako liczbę lub tekst, przy czym tekst ciężaru dopuszcza przecinek dziesiętny. W odpowiedzi weightKg jest tekstem liczbowym z kropką dziesiętną albo pustym tekstem. Data treningu nie może być przyszła.

Aktualizacja metodą PUT zastępuje cały trening. Zapis daty, ćwiczeń i serii jest wykonywany w jednej transakcji: zapisywane są wszystkie dane albo żadne. Jeżeli dwie osoby lub karty edytują ten sam wpis, ostatni zatwierdzony zapis zastępuje wcześniejszy. API nie scala konkurencyjnych zmian.

Klucz dostępu i sesja. Pole accessKey jest zwracane przy tworzeniu konta oraz zmianie klucza. Logowanie na podstawie klucza tworzy niezależną sesję. Jeżeli użytkownik ma już aktywną sesję innego konta, zmiana konta wymaga pola confirmSwitch ustawionego na true; bez potwierdzenia serwer zwraca 409. Utworzenie nowego konta przy aktywnej sesji również zwraca 409. Zmiana klucza i usunięcie konta wymagają ponownego podania klucza. Przekroczenie limitu prób operacji wskazanych w tabeli powoduje odpowiedź 429.

Obsługa błędów. Odpowiedź 400 oznacza, że serwer nie może poprawnie odczytać żądania, np. z powodu błędnego JSON lub niezgodnego typu pola. Odpowiedź 422 oznacza naruszenie reguł sprawdzanych przez aplikację. Dla walidacji formularza zwracany jest obiekt z polem code równym VALIDATION oraz listą errors; każdy element listy wskazuje pole field i komunikat message. Niepoprawna data w polu formularza jest błędem walidacji (422), natomiast nieczytelny format daty w ścieżce lub parametrze adresu powoduje 400. Treść JSON odczytywana przez trasy kont, nawyków i treningów nie może przekraczać 16 KiB.

Większość pozostałych błędów zawiera kod code i komunikat message. Odpowiedzi błędów raportu oraz limitu połączeń SSE mogą zawierać sam komunikat message. Ponowienie poprawnego żądania PUT wykonania nawyku nie tworzy duplikatu. Ponowne cofnięcie wykonania i archiwizacja potwierdzają oczekiwany stan bez powielania zmian. Usunięcie treningu, który został już usunięty, zwraca natomiast 404.

Powiadomienia SSE. Endpointy /api/events/habits i /api/events/workouts utrzymują otwarte połączenia typu text/event-stream. Przesyłają informację o potrzebie odświeżenia, bez treści dziennika. Zdarzenia ready i changed zawierają pole refresh ustawione na true. Po ich odebraniu klient pobiera aktualne dane przez REST. Zdarzenia session-ended i limit zawierają refresh ustawione na false i informują o zakończeniu sesji lub przekroczeniu limitu połączeń.

W czasie bezczynności serwer wysyła co około 15 sekund komentarz podtrzymujący połączenie. Połączenie trwa najwyżej 10 minut, po czym klient może je wznowić. Po ponownym połączeniu należy pobrać aktualny stan, ponieważ serwer nie odtwarza wcześniejszych zdarzeń. Obowiązuje limit 16 połączeń na konto i 256 na instancję aplikacji. Odrzucenie nowego połączenia powoduje odpowiedź 429. Jeżeli limit zostanie osiągnięty już podczas otwierania strumienia, serwer może wysłać zdarzenie limit w rozpoczętej odpowiedzi 200. Wygaśnięcie lub unieważnienie sesji kończy strumień.
