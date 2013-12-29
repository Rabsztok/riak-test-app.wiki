### Założenia ogólne

Stworzony przez nas benchmark składa się z aplikacji napisanej w Ruby On Rails, posiadającej interfejs pozwalający przeglądać, odsłuchiwać oraz pobierać pliki audio. Aplikacja zbudowana została w standardzie REST, posiada ona 3 zasoby reprezentujące pliki audio, każdy odpowiadający odrębnej bazie danych.

### Backend

#### Obsługa plików

Za obsługę wysyłania plików w aplikacji odpowiada gem Carrierwave. Jego niezaprzeczalną zaletą jest wsparcie dla dużej ilości metod składowania danych, co pozwoliło na zunifikowanie metody wysyłania plików przez aplikację na serwer. Każdy typ bazy danych ma utworzony własny uploader, dzięki czemu istnieje możliwość korzystania w pełni z poszczególnych zalet testowanych baz danych, jednocześnie udostępniając publicznie jednolite metody dostępu do danych.

#### Architektura

Dzięki temu rozwiązaniu możliwym stała się obsługa wszystkich trzech modelów danych za pomocą jednego kontrolera. Rozwiązanie to wynika z założeń DRY - zasoby które odzwierciedlają ten sam typ danych zostały ujednolicone wprowadzając nowy poziom abstrakcji. Doskonale widać to gdy rozpiszemy architekturę aplikacji:

-   Modele
    -   MysqlAudio
    -   RiakAudio
    -   MongodbAudio

-   Kontrolery
    -   AudiosController

-   Akcje
    -   index
    -   download
    -   new
    -   destroy

Wszystkie modele zawarte w aplikacji korzystają z wspólnego modułu o nazwie Audio. Rozszerza on je o możliwość generowania plików audio oraz zawiera akcesory do nazwy i url pliku muzycznego. Dzięki temu rozwiązaniu już na początku tworzenia aplikacji ograniczyliśmy zbędny rozrost modeli, który prowadziłby do zmniejszenia czytelności kodu.

#### Generowanie zawartości

Do stworzenia plików audio wykorzystywanych w testach użyliśmy skryptu, wykonywanego asynchronicznie przez SideKiq. Pozwoliło to na generowanie dowolnie dużego zbioru danych w formacie wav, w zależności od chwilowej potrzeby. Skrypt polega na generowaniu losowego tekstu o długości 6 zdań a następnie wywołania polecenia w powłoce UNIX

      $ echo "#{lyrics}" | espeak --stdin -s 120 --stdout > #{file.path}

Polecenie to przekazuje wygenerowany tekst do syntezatora mowy espeak, opcja -s odwołuje się do prędkości z jaką wyczytywany jest tekst przez lektora --stdout powoduje przekierowanie wyjścia z programu do powłoki systemu. Polecenie jest tworzone w oparciu o dwie zmienne aplikacji:

-   **lyrics** oznacza wygenerowany wcześniej tekst utworu.
-   **file.path** ścieżkę do tymczasowego pliku audio w którym zostanie zapisany utwór.

W rezultacie wykonania skryptu otrzymujemy utworzony obiekt jednego z modeli testowej aplikacji wraz z załączonym do niego plikiem audio w formacie wav.

#### Zadania w tle

Do wykonywania obciążających zadań takich jak testowanie aplikacji, czy generowanie plików audio użyliśmy gema Sidekiq. Korzystając z bazy danych Redis oraz wykonując zadania współbeżnie pozwala na kilkukrotne zwiększenie tempa zapełniania bazy danych.

### Frontend

#### Użyte technologie

Do utworzenia pierwszej wersji aplikacji zastosowaliśmy wygenerowane pliki scaffold, korzystając z wbudowanych generatorów Ruby on Rails oraz gemu "twitter-bootstrap-rails". Niewielkim nakładem pracy otrzymaliśmy funkcjonalny frontend zgodny z wzorcem architektury REST. Po ukończeniu prac związanych z generowaniem plików audio oraz obsługą wszystkich testowanych baz danych, uporządkowaliśmy widoki pozostawiając jedynie paginowany widok listy plików. Odpowiadający dzięki odpowiedniemu routingowi na jednoczesną obsługę wszystkich trzech zasobów aplikacji bez znaczących modyfikacji.

#### Framework

Do stworzenia estetycznego frontendu użyliśmy frameworku Twitter Bootstrap. Co pozwoliło osiągnąć w niedługim czasie zadowalający efekt wizualny.

![indeks](images/application.png)

### 8Merch.com

8Merch.com jest serwisem internetowym umożliwiającym niezależnym muzykom stworzenie sklepu internetowego wraz z obsługą serwisów społecznościowych. Jedną z kluczowych funkcji oferowanych przez platformę jest możliwość streamingu plików audio w sklepach muzyków.

### Skalowalność

W związku z powstawaniem kolejnych sklepów i co za tym idzie bazy plików audio, postanowiliśmy zmienić dotychczasową architekturę na oferującą lepszą skalowalność. Postanowiliśmy zbadać wydajność pod zróżnicowanym obciążeniem w wypadku składowania plików w bazie danych Riak. By test był miarodajny, postanowiliśmy poddać testom także rozwiązanie oparte na bazie danych mysql - czyli bazę obecnie stosowaną w aplikacji 8merch. Nasze obawy przede wszystkim dotyczą opóźnień w dostępie do danych, prowadzących do rosnącego niezadowolenia użytkowników.

### Niezawodność

Elementem motywującym do migracji plików do bazy danych Riak, jest także fakt zapewnienia przez nią dużo lepszej ochrony danych oraz możliwość wykorzystania kilku serwerów do zbudowania chmury, w której każda maszyna odpowiadałaby jednemu węzłowi bazy danych, zapewniając niezwykle wysoką niezawodność systemu. Obecna metoda przechowywania danych, polega na przechowywaniu plików na pojedyńczym serwerze, wraz z cyklicznymi backupami przy pomocy programu rsync. Rozwiązanie to z pewnością w niedługim czasie doprowadzi do problemu w postaci niewystarczającej przestrzeni dyskowej. Uzyskanie dostępu do plików przechowywanych na kilku maszynach wymaga dedykowanego rozwiązania, które Riak oferuje w standardzie.

Instrukcja instalacji dotyczy systemów z rodziny Debian i Ubuntu, instrukcje instalacji na innych systemach operacyjnych są szczegółowo opisane na stronie http://docs.basho.com/riak/latest/

### Instalacja bazy Riak

Pierwszym krokiem instalacji projektu jest zainstalowanie pakietów niezbędnych do używania bazy Riak. Do ich instalacji użyty został menedżer pakietów systemu debian apt-get:

    $ sudo apt-get install erlang build-essential libc6-dev-i386 git

Samą bazę danych postanowiliśmy skompilować ze źródła używając następującyh kroków:

    $ wget http://s3.amazonaws.com/downloads.basho.com/riak/1.4/1.4.2/riak-1.4.2.tar.gz
    $ tar zxvf riak-1.4.2.tar.gz
    $ cd riak-1.4.2
    $ make rel

To czy instalacja przebiegła pomyślnie, można sprawdzić uruchamiając testowy węzeł i komendę ping:

    $ riak start
    $ riak ping
    => pong

### Konfiguracja bazy Riak

Konfigurację przeprowadzamy w katalogu w którym wcześniej kompilowaliśmy Riaka, korzystając z programu Rebar stworzymy klaster składający się z 5 węzłów.

Tworzymy węzły:

    $ make devrel DEVNODES=5

Powyższa komenda stworzyła w obecnym katalowu folder dev zawierający nowo utworzone węzły:

    $ cd dev; ls
    => dev1       dev2       dev3       dev4       dev5

Następnie uruchamiamy każdy węzeł z osobna:

    $ dev1/bin/riak start
    $ dev2/bin/riak start
    $ dev3/bin/riak start
    $ dev4/bin/riak start
    $ dev5/bin/riak start

Podczas tworzenia węzłów możemy otrzymać komunikat zalecający zwiększenie limitu otwartych deskryptorów (ulimit). Zgodnie z zaleceniem zwiększamy limit:

    $ ulimit -n 4096

### Tworzenie klastra

Tworzymy następnie klaster - dołączamy węzły od 2 do 5 do pierwszego węzła:

    $ dev2/bin/riak-admin cluster join dev1@127.0.0.1
    $ dev3/bin/riak-admin cluster join dev1@127.0.0.1
    $ dev4/bin/riak-admin cluster join dev1@127.0.0.1
    $ dev5/bin/riak-admin cluster join dev1@127.0.0.1

Dokonujemy przeglądu planu i zatwierdzamy powyższe zmiany:

    $ dev1/bin/riak-admin cluster plan
    $ dev1/bin/riak-admin cluster commit

Teraz, gdy dysponujemy już działającym klastrem, możemy sprawdzić, czy działa on poprawnie komendą:

    $ dev1/bin/riak-admin member-status

### Podział pracy

Nasz projekt rozpoczęliśmy od przedyskutowania zakresu obowiązków podczas tworzenia aplikacji oraz jej testowania. Ostatecznie podział pracy wyglądał następująco:

Maciej Walusiak:

-   Udostępnienie platformy sprzętowej.
-   Stworzenie oraz konfiguracja środowiska systemowego.
-   Utworzenie aplikacji Ruby on Rails wraz z integracją baz danych.
-   Stworzenie i skonfigurowanie baz danych.
-   Organizacja pracy poprzez utworzenie projektu na platformie github oraz trello.

Paweł Drożański: \* Napisanie wstępu do pracy inżynierskiej. \* Zbadanie możliwości testowania wydajności aplikacji w zależności od wybranej bazy danych. \* Zaimplementowanie skryptów testujących aplikację. \* Wykonanie testów porównujących wydajność baz danych. \* Sporządzenie raportu z wykonanych testów.

### Użyte narzędzia

#### Github

Platformę github wykorzystywaliśmy przede wszystkim jako system kontroli wersji. Pozwoliło to nam na bieżąco kontrolować jakość kodu. Ponadto Strony Wiki utworzonego repozytorium posłużyły jako miejsce w którym na bieżąco pisaliśmy kolejne fragmenty dokumentacji oraz pracy inżynierskiej.

![github](images/github.png)

#### Trello

Od początku projektu postęp naszej pracy śledziliśmy korzystając z platformy Trello, pozwalało to w prosty i klarowny sposób śledzić stopień zaawansowania prac w trakcie trwania projektu.

![Trello](images/trello.png)

### Problemy

Problemy jakie mamy w 8merch, to składowanie plików na dysku, a zatem brak jakichkolwiek mechanizmów bezpieczeństwa przeciw utratom plików oraz sekwencyjny sposób dostępu do plików audio składowanych na dysku. W naszej pracy zostaną przetestowane różne konfiguracje baz pozwalające rozwiązać powyższe problemy - przechowywanie plików na dysku oraz sekwencyjny dostęp do plików. Testy zostaną przeprowadzone na trzech bazach - relacyjnej MySQL, nierelacyjnej Mongodb oraz rozproszonej Riak. Przetestujemy sytuację gdy informacje o plikach znajdują się w bazie, a pliki na dysku oraz informacje i pliki w bazie.

### 2 podejścia

Pierwsze, gdy baza danych ulega awarii. W przypadku relacyjnej bazy danych MySQL oraz nierelacyjnej Mongodb w momecie awarii nie ma dostępu do bazy. Baza danych Riak nie powinna w żaden sposób ucierpieć na awarii, ze względu na swój rozproszony charakter. Dostęp do danych może w niewielkim stopniu zostać zaburzony, ale po krótkim okresie czasu powinien wrócić do wartości sprzed anomalii, co przetestujemy. Awaria zostanie zasymulowana przez wyłączanie węzła w bazie Riak. Dodamy też węzły do bazy Riak i sprawdzimy czy skalowanie jest liniowe, zgodnie z założeniami teoretycznymi bazy.

Drugie podejście gdy baza działa prawidłowo. Stworzymy środowisko, w którym mamy 95% metod typu ‘GET’ odczytujących piosenki i 5% metod ‘POST’ zapisujących piosenki do bazy, a także bardziej zrównoważone obciążenie 70% zapytań ‘GET’ i 30% zapytań ‘POST’. Wszystkie zapytania będą tworzone wielowątkowo na hoście, na którym znajduje się baza. Następnie kolejkowane i przetwarzanie w tle przez Sidekiq.

### Środowisko

Utworzenie środowiska testującego na hoście z bazami, pozwoli nam wyeliminować czynniki zaburzające pomiary - prędkość łącza internetowego do hosta, narzut związany z dostępem do systemu plików oraz czas dostępu do interfejsu sieciowego.

### Dane wynikowe

Dane jakie interesują nas to: czas dostępu oraz ilość requestów, które obsłuży baza danych. Zwizualizujemy dane na wykresach trójwymiarowych. Obliczona funkcja czasu dostępu będzie zależna od czasu symulacji i ilości zapytań.

### Wnioski

Spodziewamy się, że do pewnego poziomu requestów MySQL oraz Mongodb będą w stanie obsłużyć większą ilość zapytań niż Riak. Natomiast od pewnego progu będzie widać problemy z przetwarzaniem zapytań w bazie MySQL i Mongodb, a tym samym uzasadnione stosowanie bazy Riak.

### Co? Przedmiot, problem

Dzisiejszy internet stawia przed dostarczycielami usług sieciowych o wiele większe wymagania niż jeszcze kilka lat temu. Sprzyja temu zjawisku zwiększenie przepustowości łącz oraz upowszechnienie się usług wymagających ciągłego i szybkiego dostępu do sieci - odtwarzanie filmów, słuchanie muzyki, przetwarzanie dokumentów w chmurze, obsługa milionów zapytań na sekundę, gry sieciowe.Problemy, które za sobą pociągają i z którymi programiści, administratorzy oraz szeroko pojęty “biznes” musi się mierzyć każdego dnia, są zgoła inne. Narzędzia, które jeszcze kilka lat temu były bardzo wydajne, dzisiaj już nie są. Przyrost ilości informacji, który podlega prawu Moore’a, zmusza analityków oraz programistów do korzystania z coraz to nowszych i wydajniejszych rozwiązań do przechowywania i serwowania informacji. Informacje, ze względu na ich ilość, przechowywane są w bazach danych. Nie każda baza danych pozwala w jednakowy sposób spełnić określone cele biznesowe. Jak zdrowy rozsądek podpowiada, do zapisu i odczytu danych graczy w sieciowej grze komputerowej, nie można użyć bazy o niskiej przepustowości i wysokiej niezawodności. Relacyjne bazy danych, które datuje się na 1970 rok, używane do przechowywania danych, są bardzo wydajne oraz niezawodne - przy stosunkowo niewielkich ilościach danych. Szeroko pojęty przemysł spotkał w pewnym momencie barierę przepustowości, którą relacyjne bazy danych nie były w stanie pokonać. Zostały podjęte próby poradzenia sobie z tym wąskim gardłem. Wzrok wszystkich informatyków został skierowany na bazy nieralacyjne NoSQL, które jak się okazało są o wiele wydajniejsze w nowoczesnych zastosowaniach - Web 2.0.

### Jak? (Metoda , krótko)

Przedmiotem pracy inżynierskiej będzie projekt i implementacja bazy danych Riak do przechowywania plików audio oraz porównanie tego rozwiązania z innymi silnikami baz danych. Zarówno relacyjnych (MySQL/MariaDB, PostgreSQL), jak i nierelacyjnych (CouchDB, MongoDB). Problem jaki należy rozwiązać, to stworzenie rozwiązania które zapewnia ciągłą dostępność zapisu i odczytu danych, odporność na awarie nodów oraz jak najlepszą skalowalność ze względu na ciągłą i gwałtowną przyrostowość plików audio w systemie. Rozwiązanie jakie proponujemy, to aplikacja sieciowa w paradygmacie SOA napisana w języku Ruby i framework’u Rails.

Aplikacja będzie składała się z dwóch modułów: 1. za pomocą pierwszego modułu naszej aplikacji, będzie można wgrywać, odtwarzać oraz kasować pliki muzyczne, 2. za pomocą drugiego modułu będziemy mieć możliwość przetestować wydajność operacji na różnych bazach danych podłączonych do naszej aplikacji.

Przeglądarka będzie komunikowała się z naszą aplikacją przy pomocy protokołu HTTP w standardzie REST. Dane zapisane w bazie będą w postaci BLOB (Binary Large Object).

### Dlaczego? Źródła problemu badawczego

W dzisiejszych czasach istnieje bardzo duży problem z dostępnością do danych, zarówno pod kątem niezawodności jak i czasu dostępu. Platforma blogowa EklaBlog, umożliwiająca użytkownikom zakładanie blogów, wgrywanie plików muzycznych oraz ich ściąganie przez innych użytkowników, bardzo szybko zaczęła dostrzegać problemy z wydajnością przy wzrastającej ilości danych. Inżynierowie w EklaBlog szybko zauważyli, że ich ówczesna architektura. bardzo szybko będzie wąskim gardłem. Potrzebowali narzędzia, które nigdy nie utraci danych, będzie skalowało się szybko i łatwo z ciągłą niską latencją. Po wielu próbach z innymi rozwiązaniami, jak sieciowe systemy plików oraz klasyczne przechowywanie dyskowych, zdecydowali się na bazę Riak. Riak, posiadający model danych klucz/wartość, dostarcza łatwy interfejs do serwowania dużych wolumenów danych plików graficznych, muzyki oraz dokumentów.

Coraz więcej internetowych startup’ów , jak i dużych firm zaczyna korzystać z rozwiązania jakie dają nierelacyjne bazy danych, w tym Riak: \* Moz - dostarcza oprogramowanie analityczne do śledzenia ruchu wewnątrz i do wewnątrz portali internetowych (bazy: początkowo MySQL, następnia Cassandra). Aktualnie uzywają Riak’a - 11 nodów w klastrze, 27000 klientów. Pojemność klastra 8 TB, 700 GB per node, \* ooVoo - webinaria przez sieć. 85 mln unikalnych użytkowników na świecie, 2.5 mln użytkowników produkuje 300 mln minut materiałów wideo każdego dnia i 1000 wiadomości / sek. Codziennie dodawane jest 40 GB danych do nodów, \* Superfeedr - dostarcza API do odczytu danych dot. RSS w czasie rzeczywistym (podobne do Google Reader). 23 miliardy wiadomości, 1 mln wiadomości publikowany codziennie i 6 nodów w klastrze Rovio (autorzy gry Angry Birds). Na dzień 1 marca 2013, ich gry zostały ściągnięte 1.7 miliarda razy przez miliony aktywnych użytkowników. \* Flywheel - platforma mobilna, z której korzysta ponad połowa taksówek w San Francisco i taksówki w Los Angeles. 8 nodów w każdym klastrze, 25000-30000 żądań zapisu i 50000-60000 odczytu każdego dnia.

### Po co? Implikacje, konsekwencje, walory

Zaprojektowanie i wykonanie bazy danych do przechowywania plików muzycznych będzie miało zastosowanie w projekcie 8merch.com - internetowej platformie dla wykonawców muzyki. Ze względu na mnogość rozwiązań, mamy w dzisiejszych czasach możliwość wyboru rozwiązania dla danego problemu (“Data centric models”). Nie musimy ograniczać założeń problemu do dostępnych narzędzi.

Optymalną architekturę dla systemu cechują następujące walory: \* niski koszt (preferowany open source) \* prosta implementacja i wdrożenie \* wysoka wydajność \* wysoka skalowalność \* niezawodność \* zdolność do zmiany schematu danych ‘online’

Przykłady firm o modelu "data driven": \* Facebook \* Twitter \* LinkedIn \* Zynga \* Groupon \* Quora \* Apple \* FourSquare
