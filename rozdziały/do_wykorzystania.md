Problem jaki należy rozwiązać, to stworzenie rozwiązania które zapewnia ciągłą dostępność zapisu i odczytu danych, odporność na awarie węzłów z danymi oraz jak najlepszą skalowalność ze względu na ciągły i gwałtowny przyrost plików audio w systemie.

Rozwiązanie jakie proponujemy, to aplikacja sieciowa w paradygmacie SOA napisana w języku Ruby i frameworku Rails.

Aplikacja będzie składała się z dwóch modułów:

  1. za pomocą pierwszego modułu można wgrywać, odtwarzać oraz kasować pliki muzyczne,
  2. za pomocą drugiego będziemy mamy możliwość przetestowania wydajności różnych baz podłączonych do naszej aplikacji.
Relacyjne bazy danych, które datuje się na 1970 rok, używane do przechowywania danych są bardzo wydajne oraz niezawodne - przy stosunkowo niewielkich ilościach danych. Szeroko pojęty przemysł
spotkał w pewnym momencie barierę przepustowości, którą relacyjne bazy danych nie były w stanie pokonać. Zostały podjęte próby poradzenia sobie z tym wąskim gardłem. Zainteresowanie bazami nieralacyjnymi
NoSQL było duże. Bazy, które jak się okazało, są o wiele wydajniejsze w&nbsp;nowoczesnych zastosowaniach -- Web 2.0.


Przeglądarka będzie komunikowała się z naszą aplikacją przy pomocy protokołu HTTP w standardzie REST. Dane zapisane w bazie będą w postaci BLOB (Binary Large Object).

W dzisiejszych czasach istnieje bardzo duży problem z dostępnością do danych, zarówno pod kątem niezawodności jak i czasu dostępu. Platforma blogowa EklaBlog, umożliwiająca użytkownikom zakładanie blogów, wgrywanie plików muzycznych oraz ich ściąganie przez innych użytkowników, bardzo szybko zaczęła dostrzegać problemy z wydajnością przy wzrastającej ilości danych. Programiści w&nbsp;EklaBlog szybko zauważyli, że ich ówczesna architektura. bardzo szybko będzie wąskim gardłem. Potrzebowali narzędzia, które nigdy nie utraci danych, będzie skalowało się szybko i łatwo z ciągłą niską latencją. Po wielu próbach z innymi rozwiązaniami, jak sieciowe systemy plików oraz klasyczne przechowywanie dyskowych, zdecydowali się na bazę Riak. Riak, posiadający model danych klucz/wartość, dostarcza łatwy interfejs do serwowania dużych wolumenów danych plików graficznych, muzyki oraz dokumentów.

Coraz więcej internetowych startupów, jak i dużych firm zaczyna korzystać z rozwiązania jakie dają nierelacyjne bazy danych, w tym Riak:

  * Moz -- dostarcza oprogramowanie analityczne do śledzenia ruchu wewnątrz i do wewnątrz portali internetowych (11 wezłów w klastrze, 27000 klientów, pojemność klastra 8 TB, 700 GB per node),
  * ooVoo -- webinaria przez sieć (85 mln unikalnych użytkowników na świecie, 2.5 mln użytkowników produkuje 300 mln minut materiałów wideo każdego dnia i 1000 wiadomości / sek),
  * Superfeedr -- dostarcza API do odczytu danych dot. RSS w czasie rzeczywistym (23 miliardy wiadomości, 1 mln wiadomości publikowany codziennie i 6 wezłów w klastrze),
  * Rovio -- producent gier komputerowych, autorzy gry Angry Birds (na dzień 1 marca 2013, ich gry zostały ściągnięte 1.7 miliarda razy przez miliony aktywnych użytkowników),
  * Flywheel -- platforma mobilna, z której korzysta ponad połowa
    taksówek w San Francisco Los Angeles (8 węzłów  w każdym klastrze, 25000-30000 żądań zapisu i 50000-60000 odczytu każdego dnia).

Zaprojektowanie i wykonanie bazy danych do przechowywania plików muzycznych będzie miało zastosowanie w projekcie 8merch.com - internetowej platformie dla wykonawców muzyki.
Ze względu na mnogość rozwiązań, mamy w dzisiejszych czasach możliwość wyboru rozwiązania dla danego problemu (“Data centric models”). Nie musimy ograniczać założeń problemu do dostępnych narzędzi.

Optymalną architekturę dla systemu cechują następujące walory:

  * niski koszt (preferowany open source),
  * prosta implementacja i wdrożenie,
  * wysoka wydajność,
  * wysoka skalowalność,
  * niezawodność,
  * zdolność do zmiany schematu danych ‘online’.

