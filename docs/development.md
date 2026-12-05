# Budowanie, testowanie i wdrażanie

## Dwa sposoby korzystania z tych samych źródeł

Lokalnie aplikację można zbudować z ZIP, bez GitHuba, Dockera i hostingu.
Wymagania, skrypty i polecenia znajdują się w [local-running.md](local-running.md).
Maven i npm pobierają zależności, a Spring obsługuje gotowy interfejs React.
Osobna baza nawyki_test służy wyłącznie testom.

Wersja publiczna działa na jednym VPS OVHcloud: aplikacja, PostgreSQL i Caddy
są uruchamiane przez Docker Compose. DNS i proxy obsługuje Cloudflare.
Node, Maven i JDK są potrzebne do budowania obrazu, nie jako usługi produkcyjne.

## Automatyczna publikacja

1. Zmiana trafia do GitHub. PR oraz main przechodzą weryfikację.
2. Actions sprawdza diagnostykę instalatora, buduje źródła przez
   setup-local.sh --build-only i uruchamia testy JavaScript oraz Maven verify.
3. Testy integracyjne używają jednorazowego PostgreSQL, bez danych wersji publicznej.
4. Poprawnie zweryfikowany, aktualny main jest budowany do obrazu i publikowany
   jako wydanie deploy-<pełny SHA> wraz z sumą SHA-256.
5. Timer na VPS pobiera wydanie, sprawdza archiwum i uruchamia obraz.
   Nieudana kontrola gotowości przywraca poprzedni obraz, jeśli jest dostępny.

Nie przekazujemy klucza SSH do GitHub Actions. VPS pobiera publiczne wydania,
a hasła bazy pozostają na serwerze. Cofnięcie obrazu nie cofa migracji SQL.
Szczegóły operacyjne: [deploy/README.md](../deploy/README.md).

## Stan zakończenia implementacji

Konta, nawyki, treningi, serie, raporty i oba SSE są zaimplementowane.
W tygodniowym celu nawyku okres trwa siedem dni od startDate; szczegółowe zasady
archiwizacji i bieżących okresów opisuje [statistics.md](statistics.md).
Autor potwierdził działanie wersji publicznej oraz lokalnej instalacji na Kali.
Wyniki testów są zapisane w [verification.md](verification.md).

Końcowe czynności oddania obejmują PDF według szablonu, sprawdzenie objętości
i czystego ZIP źródeł. Nie oznaczają planowania kolejnych funkcji aplikacji.
