Akademia Górniczo-Hutnicza
im. Stanisława Staszica w Krakowie

---

Wydział Elektrotechniki, Automatyki, Informatyki i Inżynierii Biomedycznej
KATEDRA INFORMATYKI STOSOWANEJ

## Wstęp

### Co? Przedmiot, problem

Dzisiejszy internet stawia przed dostarczycielami usług sieciowych o wiele większe wymagania niż jeszcze kilka lat temu. Sprzyja temu zjawisku zwiększenie przepustowości łącz oraz upowszechnienie się usług wymagających ciągłego i szybkiego dostępu do sieci - odtwarzanie filmów, słuchanie muzyki, przetwarzanie dokumentów w chmurze, obsługa milionów zapytań na sekundę, gry sieciowe.Problemy, które za sobą pociągają i z którymi programiści, administratorzy oraz szeroko pojęty “biznes” musi się mierzyć każdego dnia, są zgoła inne. Narzędzia, które jeszcze kilka lat temu były bardzo wydajne, dzisiaj już nie są.
Przyrost ilości informacji, który podlega prawu Moore’a, zmusza analityków oraz programistów do korzystania z coraz to nowszych i wydajniejszych rozwiązań do przechowywania i serwowania informacji. Informacje, ze względu na ich ilość, przechowywane są w bazach danych. Nie każda baza danych pozwala w jednakowy sposób spełnić określone cele biznesowe. Jak zdrowy rozsądek podpowiada, do zapisu i odczytu danych graczy w sieciowej grze komputerowej, nie można użyć bazy o niskiej przepustowości i wysokiej niezawodności.
Relacyjne bazy danych, które datuje się na 1970 rok, używane do przechowywania danych, są bardzo wydajne oraz niezawodne - przy stosunkowo niewielkich ilościach danych. Szeroko pojęty przemysł spotkał w pewnym momencie barierę przepustowości, którą relacyjne bazy danych nie były w stanie pokonać. Zostały podjęte próby poradzenia sobie z tym wąskim gardłem. Wzrok wszystkich informatyków został skierowany na bazy nieralacyjne NoSQL, które jak się okazało są o wiele wydajniejsze w nowoczesnych zastosowaniach - Web 2.0.

### Jak? (Metoda , krótko)

Przedmiotem pracy inżynierskiej będzie projekt i implementacja bazy danych Riak do przechowywania plików audio oraz porównanie tego rozwiązania z innymi silnikami baz danych. Zarówno relacyjnych (MySQL/MariaDB, PostgreSQL), jak i nierelacyjnych (CouchDB, MongoDB).
Problem jaki należy rozwiązać, to stworzenie rozwiązania które zapewnia ciągłą dostępność zapisu i odczytu danych, odporność na awarie nodów oraz jak najlepszą skalowalność ze względu na ciągłą i gwałtowną przyrostowość plików audio w systemie.
Rozwiązanie jakie proponujemy, to aplikacja sieciowa w paradygmacie SOA napisana w języku Ruby i framework’u Rails.

Aplikacja będzie składała się z dwóch modułów:
  1. za pomocą pierwszego modułu naszej aplikacji, będzie można wgrywać, odtwarzać oraz kasować pliki muzyczne,
  2. za pomocą drugiego modułu będziemy mieć możliwość przetestować wydajność operacji na różnych bazach danych podłączonych do naszej aplikacji.

Przeglądarka będzie komunikowała się z naszą aplikacją przy pomocy protokołu HTTP w standardzie REST. Dane zapisane w bazie będą w postaci BLOB (Binary Large Object).

### Dlaczego? Źródła problemu badawczego

W dzisiejszych czasach istnieje bardzo duży problem z dostępnością do danych, zarówno pod kątem niezawodności jak i czasu dostępu. Platforma blogowa EklaBlog, umożliwiająca użytkownikom zakładanie blogów, wgrywanie plików muzycznych oraz ich ściąganie przez innych użytkowników, bardzo szybko zaczęła dostrzegać problemy z wydajnością przy wzrastającej ilości danych. Inżynierowie w EklaBlog szybko zauważyli, że ich ówczesna architektura. bardzo szybko będzie wąskim gardłem. Potrzebowali narzędzia, które nigdy nie utraci danych, będzie skalowało się szybko i łatwo z ciągłą niską latencją. Po wielu próbach z innymi rozwiązaniami, jak sieciowe systemy plików oraz klasyczne przechowywanie dyskowych, zdecydowali się na bazę Riak. Riak, posiadający model danych klucz/wartość, dostarcza łatwy interfejs do serwowania dużych wolumenów danych plików graficznych, muzyki oraz dokumentów.

Coraz więcej internetowych startup’ów , jak i dużych firm zaczyna korzystać z rozwiązania jakie dają nierelacyjne bazy danych, w tym Riak:
  * Moz - dostarcza oprogramowanie analityczne do śledzenia ruchu wewnątrz i do wewnątrz portali internetowych (bazy: początkowo MySQL, następnia Cassandra). Aktualnie uzywają Riak’a - 11 nodów w klastrze, 27000 klientów. Pojemność klastra 8 TB, 700 GB per node,
  * ooVoo - webinaria przez sieć. 85 mln unikalnych użytkowników na świecie, 2.5 mln użytkowników produkuje 300 mln minut materiałów wideo każdego dnia i 1000 wiadomości / sek. Codziennie dodawane jest 40 GB danych do nodów,
  * Superfeedr - dostarcza API do odczytu danych dot. RSS w czasie rzeczywistym (podobne do Google Reader). 23 miliardy wiadomości, 1 mln wiadomości publikowany codziennie i 6 nodów w klastrze
Rovio (autorzy gry Angry Birds). Na dzień 1 marca 2013, ich gry zostały ściągnięte 1.7 miliarda razy przez miliony aktywnych użytkowników.
  * Flywheel - platforma mobilna, z której korzysta ponad połowa taksówek w San Francisco i taksówki w Los Angeles. 8 nodów w każdym klastrze, 25000-30000 żądań zapisu i 50000-60000 odczytu każdego dnia.

### Po co? Implikacje, konsekwencje, walory

Zaprojektowanie i wykonanie bazy danych do przechowywania plików muzycznych będzie miało zastosowanie w projekcie 8merch.com - internetowej platformie dla wykonawców muzyki.
Ze względu na mnogość rozwiązań, mamy w dzisiejszych czasach możliwość wyboru rozwiązania dla danego problemu (“Data centric models”). Nie musimy ograniczać założeń problemu do dostępnych narzędzi. 

Optymalną architekturę dla systemu cechują następujące walory:
  * niski koszt (preferowany open source)
  * prosta implementacja i wdrożenie
  * wysoka wydajność
  * wysoka skalowalność
  * niezawodność
  * zdolność do zmiany schematu danych ‘online’

Przykłady firm o modelu "data driven":
  * Facebook
  * Twitter
  * LinkedIn
  * Zynga
  * Groupon
  * Quora
  * Apple
  * FourSquare
