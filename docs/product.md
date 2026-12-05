# Zakres aplikacji

## Cel

Pomóc użytkownikowi zaplanować powtarzalne działania, szybko zaznaczać wykonanie i wiarygodnie oceniać regularność. Tracker nawyków jest głównym produktem. Minimalny dziennik treningu siłowego uzupełnia temat 15, nie zastępując aplikacji treningowej.

## Ekrany

1. Dzisiaj: nawyki zaplanowane na wybrany dzień, oznaczanie i cofanie wykonania, osobna lista elastycznych celów tygodniowych.
2. Nawyki: tworzenie, zmiana nazwy, szczegóły, historia, serie i archiwizacja.
3. Treningi: lista wpisów i formularz daty, ręcznych nazw ćwiczeń i poszczególnych serii z powtórzeniami oraz opcjonalnym ciężarem w kg. Odczyt, poprawianie i usuwanie wpisów.
4. Podsumowanie: tydzień/miesiąc, wykonania i cele nawyków, bieżące i najlepsze serie, liczba treningów.

Nie dodajemy katalogu ćwiczeń, planów, szablonów treningowych, timera, rekordów, szacowania maksymalnego ciężaru, filmów, integracji z zegarkiem ani automatycznego powiązania treningu z nawykiem. Brak czatu, rankingów, powiadomień push i offline sync.

## Reguły nawyków

- Harmonogramy: codziennie, niepusty zbiór dni tygodnia albo N różnych dni w kolejnych siedmiodniowych okresach od daty rozpoczęcia (1–7).
- Każdy nawyk ma datę rozpoczęcia. Nazwa jest niepusta po usunięciu zewnętrznych spacji.
- Jedno wykonanie na nawyk i lokalną datę. Idempotentny zapis; unikalność również w bazie.
- Nawyk jest binarny. Cele ilościowe pozostają w nazwie, bez pomiaru jednostek.
- Można uzupełniać historię od daty rozpoczęcia, nie można oznaczać przyszłości. Dla harmonogramu konkretnych dni zapis jest dozwolony tylko w dzień zaplanowany.
- Dni niezaplanowane nie przerywają serii. Seria codzienna / wybranych dni liczy kolejne wykonane wystąpienia harmonogramu.
- Dzisiejszy niewykonany termin nie przerywa jeszcze serii z wczoraj; pominięty zamknięty termin już tak.
- Cel N dni liczy różne daty w stałych okresach siedmiu dni od daty rozpoczęcia nawyku (np. środa–wtorek). Nie jest to ruchome okno ostatnich siedmiu dni. Nadwyżka jest dozwolona i widoczna jako liczba wykonań, ale realizację celu ograniczamy do 100%.
- Seria celu tygodniowego jest liczona w tygodniach, nie dniach. Nieukończony bieżący tydzień nie jest porażką. Osiągnięty cel bieżącego tygodnia może przedłużyć serię.
- Nieukończone bieżące okresy pokazujemy jako „w toku”, a nie jako zamknięty wynik. Przyszłe terminy nie wchodzą do mianownika realizacji do dzisiaj.
- Serie i statystyki wynikają z historii. Nie zapisujemy niezależnego, ręcznie aktualizowanego licznika serii.
- Strefa czasowa aplikacji to Europe/Warsaw; interfejs nie udostępnia jej zmiany.
- Harmonogram nie jest edytowalny w pierwszej wersji. Archiwizacja i nowy nawyk zastępują zmianę reguł historycznych.
- Archiwizacja zachowuje historię i wyłącza kolejne terminy od lokalnej daty archiwizacji. Korekty wcześniejszych wykonań są dozwolone; nowe wykonania od tej daty nie.

Pierwszy tydzień zawsze trwa siedem dni od daty startu; cel nie jest proporcjonalnie obniżany. Przy archiwizacji nieosiągnięty skrócony ostatni okres ma status PARTIAL i nie przerywa serii; osiągnięty cel zalicza okres. Zamknięty pełny tydzień bez celu przerywa serię. Serie zarchiwizowanych nawyków zatrzymujemy na końcu ich aktywności. Raport kalendarzowego tygodnia (poniedziałek–niedziela) lub miesiąca pokazuje wykonania tylko z wybranego zakresu; osobne wiersze tygodniowych celów pokazują całe siedmiodniowe okresy przecinające zakres, z jawnymi datami. Serie są zawsze liczone z całej historii do dzisiaj, niezależnie od filtra raportu.

## Minimalny trening siłowy

Trening ma lokalną datę nie późniejszą niż dzisiaj, co najmniej jedno ćwiczenie i co najmniej jedną serię w każdym ćwiczeniu. Każda seria ma dodatnią całkowitą liczbę powtórzeń i opcjonalny nieujemny ciężar dziesiętny w kg. Brak ciężaru oznacza brak jego rejestrowania, np. ćwiczenie z masą ciała. Nie używamy float do zapisu ciężaru w domenie; stosujemy BigDecimal.

Kolejność ćwiczeń i serii jest zachowana. Zapis lub aktualizacja całego treningu jest atomowa. Przykład: przysiad 8 × 40 kg, 8 × 40 kg, 6 × 40 kg to trzy odrębne serie. Zapis treningu nie odznacza nawyku „Idź na trening”.

## Kryteria akceptacji

| ID | Historyjka użytkownika | Kryteria akceptacji | Status |
|---|---|---|---|
| US-01 | Jako użytkownik chcę wracać do prywatnego dziennika za pomocą klucza, aby korzystać z niego bez konta e-mail. | Utworzenie konta udostępnia klucz; poprawny klucz pozwala się zalogować. Użytkownik ma dostęp tylko do własnych danych. | Zrealizowane |
| US-02 | Jako użytkownik chcę ustalić harmonogram nawyku, aby zaplanować jego regularne wykonywanie. | Można utworzyć nawyk codzienny, w wybrane dni lub z celem N dni w tygodniu. Niepoprawne dane są odrzucane z komunikatami. | Zrealizowane |
| US-03 | Jako użytkownik chcę zaznaczać i cofać wykonanie nawyku, aby prowadzić poprawną historię. | Można uzupełniać dozwolone daty do dzisiaj i cofać wykonania. Ponowne zaznaczenie tej samej daty nie tworzy duplikatu. | Zrealizowane |
| US-04 | Jako użytkownik chcę przeglądać serie i podsumowania, aby ocenić regularność. | Widoczne są bieżąca i najlepsza seria oraz podsumowania tygodnia i miesiąca. Obliczenia uwzględniają harmonogram; nieukończony bieżący okres nie przerywa serii. | Zrealizowane |
| US-05 | Jako użytkownik chcę archiwizować nieaktualne nawyki, aby zachować czytelną listę. | Archiwizacja usuwa nawyk z planu od dnia archiwizacji, zachowując historię i możliwość korekty wcześniejszych wykonań. | Zrealizowane |
| US-06 | Jako użytkownik chcę zapisywać treningi, aby móc wracać do ćwiczeń i wykonanych serii. | Trening zawiera datę, ćwiczenia i serie z powtórzeniami oraz opcjonalnym ciężarem. Można go wyświetlić, edytować i usunąć; wszystkie dane wpisu zapisują się razem albo zapis jest w całości wycofywany. | Zrealizowane |
| US-07 | Jako użytkownik chcę widzieć zmiany w drugiej otwartej karcie, aby pracować na aktualnych danych. | Zmiany nawyków i treningów odświeżają właściwe widoki przez dwa strumienie SSE, bez ręcznego przeładowania i bez nadpisywania niezapisanego formularza treningu. | Zrealizowane |
| US-08 | Jako użytkownik chcę wyeksportować lub usunąć swój dziennik, aby zarządzać własnymi danymi. | Eksport JSON obejmuje nawyki, wykonania i treningi. Usunięcie konta wymaga klucza i usuwa powiązane dane. | Zrealizowane |

Wszystkie powyższe kryteria są zaimplementowane. Automatyczne wyniki obejmują
64 testy Java, 11 JavaScript i 4 testy diagnostyki instalatora w CI.
Autor zaakceptował działanie wersji publicznej oraz 04-12-2026 potwierdził
lokalne budowanie, start HTTPS, trwałość danych i synchronizację w Firefoksie.
Ekran Dzisiaj rozdziela zaplanowane wykonania i cele tygodniowe.

## Interfejs

Polski język, responsywny układ, czytelne etykiety, obsługa klawiatury i widoczny fokus. Statusy nie mogą zależeć wyłącznie od koloru. Wygodne cele dotykowe około 44 px. Pokazujemy zapis, sukces i błąd z ponowieniem. Nie prezentujemy sukcesu bez potwierdzenia zapisu; ewentualne optymistyczne aktualizacje muszą obsługiwać wycofanie.

Puste widoki prowadzą do pierwszego wpisu. Formularze zachowują dane po błędzie. Usunięcie treningu i archiwizacja wymagają świadomej akcji. Zatwierdzono wiele pseudonimowych kont bez imienia, e-maila i hasła. Losowy klucz dostępu oraz opcjonalna prywatna zakładka służą do logowania; szczegóły w authentication.md.


Daty w interfejsie mają jawny polski zapis: DD-MM-RRRR, skróty historii DD-MM, filtr miesiąca MM-RRRR; nazwy miesięcy są polskie. Wspólny komponent DateField udostępnia wpisywanie oraz własny kalendarz z tygodniem od poniedziałku. Nie polegamy na formacie natywnych pól date/month zależnym od przeglądarki. Warstwa API i baza nadal korzystają z ISO YYYY-MM-DD. Ręczny zapis z kropką/ukośnikiem lub bez separatorów jest zawsze interpretowany dzień–miesiąc–rok i normalizowany na DD-MM-RRRR.

Usprawnienia formularzy: Podsumowanie wybiera miesiąc bezpośrednio, a tydzień strzałkami z jawnym zakresem dat. Dodaj serię kopiuje powtórzenia i opcjonalny ciężar z ostatniej serii tego samego ćwiczenia do nowego, niezależnie edytowalnego wiersza (również przy edycji treningu). Nowe ćwiczenie nadal zaczyna od pustej serii.

Treningi: Otwórz prowadzi do podglądu zapisanej daty, ćwiczeń i serii w tabelach, bez pól formularza. Edytuj otwiera formularz dopiero na żądanie. Anulowanie edycji przywraca niezmieniony podgląd, udany zapis pokazuje podgląd odpowiedzi serwera (także po utworzeniu nowego treningu). Wróć do listy zachowuje wybrany miesiąc; usunięcie z formularza wraca do listy. Pusty ciężar opisujemy jako Nie zapisano, zero pozostaje widoczne.

Dwa SSE odświeżają tylko dane zalogowanego konta. Podsumowanie reaguje na oba kanały. Własne i zdalne aktualizacje zachowują widok podczas pobierania; otwarty formularz treningu nie jest nadpisywany. Szczegóły i scenariusze akceptacji: sse.md.

## Język interfejsu

Nawyk oznacza zaplanowaną czynność, wykonanie — pojedyncze zaznaczenie w historii. Nie nazywamy nawyku zadaniem ani jego wykonania terminem. Ekran dnia: Nawyki na ten dzień, Cele tygodniowe, Wykonane: X z Y. Podsumowanie: Wykonania nawyków; serie: wykonania z rzędu albo tygodnie z rzędu. Seria w treningu zachowuje swoje odrębne znaczenie. Instrukcja historii mówi o zaznaczeniu/cofnięciu wykonania nawyku.

polish.js używa wbudowanego Intl.PluralRules('pl') dla całkowitych liczników: 1 dzień, 21 dni; 1 wykonanie, 2 wykonania, 5/12/21 wykonań, 22 wykonania; analogicznie tygodnie, treningi, serie i ćwiczenia. Po przyimku z stosujemy 1 dnia / 2 dni, np. Wykonane: 1 z 1 dnia. Testy obejmują zero, 1, 2–4, 5+, 11–14 i odpowiednie końcówki liczb trzycyfrowych. Dotyczy tekstów widocznych, komunikatów i dostępności; nazwy API i modelu pozostają technicznym kontraktem.
