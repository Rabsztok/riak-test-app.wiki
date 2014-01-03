## Testowanie

### Problem

Aktualnie wszystkie utwory muzyczne przechowywane są dysku w postaci plików audio. Generuje to następujące problemy

* problem z zarządzaniem plikami,
* możliwość łatwej utraty danych.

Problem z zarządzaniem plikami spowodowany jest potrzebą utrzymania stałego i zapamiętanego miejsca składowania plików. Nie jest możliwe łatwe przenoszenie plików i zmienianie kodu aplikacji. W przypadku gdy miejsce na kontenerze do przechowywania danych się skończy, potrzebna jest skomplikowana operacja migracji danych na nowy kontener, co wiąże się z dużą ilością pracy i czasu.
 
 Przy zastosowaniu powyższego modelu przechowywania danych muzycznych, utwory są podatne na usunięcie oraz utratę danych w wyniku uszkodzenia macierzy dyskowej. Ze względu na szybki rozwój, a co za tym idzie przyrost danych, przechowywanie danych w postaci plików na dysku, bardzo szybko osiągnie limit wydajności.

 Wobec problemów jakie mamy w 8merch.com, stoimy przed problemem migracji danych z dysku do bardziej wydajnego, stabilnego i łatwego do przenoszenia sposobu przechowywania danych muzycznych.
 
### Hipoteza
Wydaje nam się, że o wiele lepszym środkiem przechowywania danych muzycznych, będzie rozproszona baza danych Riak. Pozwoli nam ona rozwiązać następujące problemy:

* zarządzanie plikami będzie o wiele łatwiejsze, ze względu na rozproszony charakter bazy danych Riak,
* odporność na utratę danych, przez replikowalność partycji Riak,
* szybszy dostęp do plików przy większym obciążeniu serwera,
* lepsze zarządzanie aplikacją, poprzez usunięcie warstwy abstrakcji zarządzającej dostępem do plików na dysku.
 
### Środowisko testowe
 Środowisko testowe w jakim będziemy testować naszą aplikację składa się z następujących komponentów

* aplikacja testowa napisana przy użyciu framework'a Rails
* bazy danych MySQL
* bazy danych MongoDB
* bazy danych Riak
* zestaw skryptów w języku Ruby
 
W celu sprawdzenia bezwzględnej wydajności poszczególnych baz danych, pliki są umieszczone w bazie jako BLOB. Skrypty testujące uruchamiane są bezpośrednio na kontenerze z bazami dancyh, co pozwala nam wyeliminować czynniki, mogące zaburzyć pomiary. Do grupy czynników zaliczamy:

* prędkość łącza internetowego do kontenera z bazami,
* narzut związany z dostępem do systemu plików, w którym przechowywane były pliki wg. starego modelu,
* czas dostępu do interfejsu sieciowego hosta baz.

#### Sytuacje testowe
 Możliwe są dwie sytuacje, którym poddana jest nasza aplikacja.
 Pierwsza, gdy pod wpływem sytuacji losowej (np. brak prądu) brakuje dostępu do bazy danych. W przypadku braku dostępu do hosta baz danych MySQL oraz MongoDB, aplikacja zgłasza błąd i użytkownicy nie mogą się dostać do plików. Taka sytuacja jest absolutnie niedopuszczalna, ale możliwa. Istnieje, np. oprogramowanie monitorujące hosty naszej aplikacji, celem raportowania ich dostępności. Niestety jest to dodatkowy koszt, a także potrzeba dodatkowy host odseparowany od naszej aplikacji. To rozwiązania jednak nie rozwiązuje naszego problemu w momencie gdy zabraknie prądu na hoście monitorującym.
 W przypadku rozproszonej bazy danych Riak, nie mamy problemu w momencie gdy jeden z węzłów przestanie działać, ponieważ w każdym węźle jest przechowywane 100% danych. Sprawdziliśmy także czy w momencie włączenia dodatkowego węzła nastąpiło zaburzenie oraz wydajność bazy zmieniła się.
 Druga sytuacja, gdy cała architektura działa poprawnie i baza działa poprawnie.

Pierwszą sytuację symulujemy ręcznie wyłączając jeden z kilku węzłów bazy Riak. Jest to odpowiednikiem utraty zasilania w jednym z hostów.
Drugą sytuację symulujemy generując 100 iteracji zapytań do bazy danych. W każdej iteracji tworzonych jest odpowiednio 1, 2, 4, 8, 16, 32, 64, 128, 256 i 512 wątków. W ramach każdej iteracji stworzone wątki współbieżnie odpytują bazę o losową piosenkę. Ma to na celu jak największe urzeczywistnienie symulacji.
 
### Dane wynikowe

Dane jakie interesują nas to czas dostępu do bazy poszczególnych wątków. Pozwoli nam to ocenić w jakich zastosowaniach rozproszona baza danych sprawdzi się u nas w firmie.

### Wnioski

Spodziewamy się, że do pewnego poziomu requestów MySQL oraz Mongodb będą w stanie obsłużyć większą ilość zapytań niż Riak. Natomiast od pewnego progu będzie widać problemy z przetwarzaniem zapytań w bazie MySQL i Mongodb, a tym samym uzasadnione stosowanie bazy Riak.




### Rola wątków w aplikacjach sieciowych
Wątek (ang. thread) – część programu wykonywana współbieżnie w obrębie jednego procesu; w jednym procesie może istnieć wiele wątków. Różnica między zwykłym procesem a wątkiem polega na współdzieleniu przez wszystkie wątki działające w danym procesie przestrzeni adresowej oraz wszystkich innych struktur systemowych (np. listy otwartych plików, gniazd itp.). Procesy w przeciwieństwie do wątków posiadają niezależne zasoby.
Ta cecha ma dwie ważne konsekwencje:

1. Wątki wymagają mniej zasobów do działania i też mniejszy jest czas ich tworzenia.
2. Dzięki współdzieleniu przestrzeni adresowej (pamięci) wątki jednego zadania mogą się między sobą komunikować w bardzo łatwy sposób, niewymagający pomocy ze strony systemu operacyjnego. Przekazanie dowolnie dużej ilości danych wymaga przesłania jedynie wskaźnika, zaś odczyt (a niekiedy zapis) danych o rozmiarze nie większym od słowa maszynowego nie wymaga synchronizacji (procesor gwarantuje atomowość takiej operacji).

Wątki tego samego procesu dzielą jego zasoby. Dlatego właśnie z ekonomicznego punktu widzenia lepiej działa aplikacja wielowątkowa jeżeli chodzi o pamięć. W środowisku aplikacji sieciowych, wątki bardzo często wykorzystywane są do obsługi zadań wykonywanych w tle lub obszernych zadań asynchronicznych. Posługując się wątkami, musimy pamiętać o problemach takich jak zakleszczenie, zagłodzenie lub 'livelock'.

1.  Zakleszczenie (deadlock) – występuję gdy wątek A czeka aż wątek B skończy swoją operację a wątek B czeka aż wątek A zakończy akcję. W takiej sytuacji oczywiście algorytm nigdy nie skończy operacji, ponieważ wątki czekają na siebie nawzajem.
2. Zagłodzenie (starvation). Mamy kilka wątków i jeśli algorytm lub architektura pozwala na to, że jeden proces nigdy nie będzie miał szansy wykonania się, wtedy mówimy o zagłodzeniu procesu. 
3. Livelock – stanowi specjalny przypadek zagłodzenia. Występuje gdy obydwa procesy aby uniknąć deadlock’a zatrzymują wykonywanie kodu aby dać szansę innym wątkom na wykonanie się.

Bezpieczeństwo wątków w programowaniu współbieżnym jest pojęciem stosowanym w kontekście programów wielowątkowych. Fragmenty kodu są "wątkowo-bezpieczne" (ang. thread-safe), jeżeli funkcje wywoływane jednocześnie przez wiele wątków wykonują się prawidłowo. W szczególności musi być spełniony następujący warunek: współbieżne wątki mają dostęp do tych samych współdzielonych danych oraz dostęp do fragmentu współdzielonych danych jest możliwy dla dokładnie jednego wątku w danym czasie.
Bezpieczeństwo wątków jest kluczowym wyzwaniem w programowaniu wielowątkowym. Było ono kiedyś stosowane głównie przez przedsiębiorstwa specjalizujące się w projektowaniu systemów operacyjnych, jednak od końca lat 90. XX wieku bezpieczeństwo wątków stało się częściej spotykanym zagadnieniem. W programie wielowątkowym kilka wątków wykonuje jednocześnie operacje we współdzielonej przestrzeni adresowej. W rzeczywistości każdy wątek ma dostęp do pamięci wszystkich pozostałych wątków.




### Testowanie aplikacji sieciowych

### Rails, a wielowątkowość

Framework Ruby on Rails nie może zagwarantować kodu "thread-safe", ponieważ programista może napisać kod, który nie jest wątkowo-bezpieczny. Jednym z kilku warstw oprogramowania 'middleware' jest "Rack::Lock". Ta warstwa gwarantuje pojedyncze wykonanie wątku w jednym kwancie czasu. Jeżeli usuniemy tę warstwę, wiele wątków może być wykonywanych jednocześnie. Ruby (w wersji MRI) posiada mechanizm o nazwie GIL (Global Interpreter Lock) albo GVL (Global VM Lock / Giant VM Lock). GIL gwarantuje wykonanie pojedynczego wątku w danym czasie i w przypadku wielowątkowego kodu zapewnia przełączanie między wątkami. Ruby posiada mechanizmy wystarczające do rozpoczęcia przetwarzania następnego wątku w przypadku gdy aktualny wątek znajduje się w stanie oczekiwania na zakończenie operacji.

Możemy wyłączyć warstwę "Rack::Lock" poprzez odkomentowanie linijki w plikach development.rb lub production.rb
	config.threadsafe!
Po włączeniu tej opcji, na programistę spada odpowiedzialność za pisanie kodu bezpiecznego-wątkowo, zamiast na framework.

Możliwe jest niekorzystanie z tej opcji, pod warunkiem wykorzystania wieloprocesowego serwera aplikacji, takiego jak Unicorn czy Apache Passenger/ Nginx Passenger. Proste zapytanie Ajax zostanie zawsze wywołane z powodzeniem nawet jeżeli zostanie wysłanych nieskończenie wiele zapytań Ajax. Dzieje się tak, ponieważ wieloprocesowy serwer tworzy wiele instacji klasy Worker. Każdy Worker jest odpowiedzialny za jedną instancję naszej aplikacji.

Metoda threadsafe! posiada następujący kod

	def threadsafe!
		@preload_frameworks = true
		@cache_classes      = true
		@dependency_loading = false
		@allow_concurrency  = true
		self
	end

Pierwsza opcja ***@preload_frameworks*** zmusza framework Rails do wczesnego załadowania ładowania danych (and. eagerly loaded) w czasie startu serwera. W przypadku ustawienia tej opcji na ***FALSE*** wszystkie klasy platformy Rails będą ładowane leniwie (ang. lazy loading). Wiemy, że ładowanie samego framework'a nie jest wątkowo-bezpieczne, ale jest do tego niezbędne przed przetwarzaniem żądania.
Język programowanie Ruby posiada wiele cech metaprogramowania. Jedną z cech jest tworzenie własnych metod, zmieniających kod danej klasy 'w locie'. Opcja ***@cache_classes*** mówi czy kod klas powinien być załadowany w momencie uruchamiania serwera. Jest to o tyle ważne, że w środowisku produkcyjnym zmiana działania klasy jest wykluczona. Ponieważ wiemy, że w tym środowisku klasy nie będą modyfikowane, więc takie zmiany byłyby marnowaniem zasobów.
Opcja ***@dependency_loading*** kontroluje, czy aplikacja powinna wyszukiwać stałych (pisanych w Ruby z wielkiej litery) w momencie natrafienia na taką stałą. Wyobraźmy sobie sytuację, w której kontroler odwołuje się do modelu User, ale taki model nie został jeszcze zdefiniowany i załadowany, np. w wyniku umieszczenia go w innym kontrolerze. W przypadku gdy zmienna klasowa ***@dependency_loading*** byłaby ustawiona na ***true***, aplikacja spróbowałaby wyszukać stałej User w kodzie. Ponieważ zakładamy, że kod nie jest wątkowo bezpieczny, a więc cały został załadowany, to nie może zdarzyć się sytuacja że jakiś model nie został jeszcze załadowany. W takiej sytuacji, aplikacja rzuci wyjątkiem.
Opcja **@allow_concurrency** odpowiada za użycie **Rack::Lock middleware** w aplikacji. Warstwa pośrednia wiąże mutex z żądaniem. Rozwiązane jest to w ten sposób, ponieważ w przypadku braku kodu wątkowo bezpiecznego, mutex zapobiegnie wielu wątkom na wykonanie kodu kontrolera wielokrotnie. W przypadku usunięcia tej warstwy pośredniej, kod kontrolera może być wykonany równolegle przez wiele żądań.


### Gotowe narzędzia
Istnieje kilka narzędzi do testowania aplikacji sieciowych. w niniejszej pracy przedstawimy kilka z nich opisując ich główne cechy.


**Siege** i **Httperf** to narzędzia do testowania serwerów www. Poddają one serwer dużemu obciążeniu, co pozwala nam sprawdzić jak zachowuje się nasza aplikacja w takich warunkach.

#### Siege
**Siege** to **jednowątkowa** aplikacja poddająca serwer dużemu obciążeniu i mierząca parametry określające jego wydajność. Przykładowe zastosowanie:
	siege --time=60S http://localhost/strona/
Co spowoduje przeprowadzenie 60 sekundowego testu polegającego na wysyłaniu żadań i odbieranie strony o podanym adresie URL. W efekcie otrzymamy wynik w postaci:

	Transactions:                   1666 hits
	Availability:                 100.00 %
	Elapsed time:                  59.94 secs
	Data transferred:               8.59 MB
	Response time:                  0.03 secs
	Transaction rate:              27.79 trans/sec
	Throughput:                     0.14 MB/sec
	Concurrency:                    0.80
	Successful transactions:        1666
	Failed transactions:               0
	Longest transaction:           0.43
	Shortest transaction:           0.01

* Transactions - Ilość wywołań serwera
* Availability - Procentowy udział połączeń na gnieździe, które zostały poprawnie obsłużone przez serwerem. Nie uwzględnia błędów 400 i 500 (uwzględniane w "Failed transactions")
* Elapsed time - Czas trwania testu
* Data transferred - Ilość danych odebranych przez każdego symulowanego użytkownika
* Response time - Średni czas odpowiedzi serwera na żądanie

#### Httperf
**Httperf** pozwala na uzyskanie bardziej szczegółowych informacji. Oto przykładowy wynik:

	httperf --client=0/1 --server=localhost --port=80 --uri=/ --send-buffer=4096 --recv-buffer=16384 --num-conns=1 --num-calls=100
	Maximum connect burst length: 0

	Total: connections 1 requests 100 replies 100 test-duration 4.117 s

	Connection rate: 0.2 conn/s (4116.9 ms/conn, <=1 concurrent connections)
	Connection time [ms]: min 4116.9 avg 4116.9 max 4116.9 median 4116.5 stddev 0.0
	Connection time [ms]: connect 0.1
	Connection length [replies/conn]: 100.000

	Request rate: 24.3 req/s (41.2 ms/req)
	Request size [B]: 60.0

	Reply rate [replies/s]: min 0.0 avg 0.0 max 0.0 stddev 0.0 (0 samples)
	Reply time [ms]: response 41.2 transfer 0.0
	Reply size [B]: header 154.0 content 5405.0 footer 2.0 (total 5561.0)
	Reply status: 1xx=0 2xx=100 3xx=0 4xx=0 5xx=0

	CPU time [s]: user 0.50 system 1.10 (user 12.3% system 26.8% total 39.0%)
	Net I/O: 133.3 KB/s (1.1*10^6 bps)

	Errors: total 0 client-timo 0 socket-timo 0 connrefused 0 connreset 0
	Errors: fd-unavail 0 addrunavail 0 ftab-full 0 other 0

Zacznijmy od wywołania, które zazwyczaj wygląda tak:

	httperf --server=localhost --port=80 --uri=/ --num-conns=X --num-calls=Y

Gdzie:

	--server=localhost - oznacza nazwę (host/domena) serwera
	--port=80 - określa port na jakim serwer działa (80 domyślnie)
	--uri=/ - odnośnik w obrębie serwera, który ma być żądany
	--num-conns=X - Określa liczbę połączeń jaka zostanie stworzona w czasie testu. Dla każdego połączenia zostanie wykonanych --num-calls wywołań (żądań)
	--num-calls=Y - Ile wywołań (żądań) wykonać dla każdego połączenia

HTTPerf bardzo dobrze radzi sobie z nawiązywaniem połączeń i zbiera dane dopiero po 5 sekundach. Program swoją charakterystykę zawdzięcza serwerom mającym problemy ze startem od 0 oraz alokacją pamięci. To powoduje, że istotne dane są pominięte, a wyniki zaburzone. Ponieważ dane testowe są bardzo często 'intensywnymi', ale krótkimi seriami żądań.

#### ApacheBench (AB)

ApacheBench wchodzi w skład pakietu **apache2-utils** (Ubuntu/Debian). Przykładowe użycie może wyglądać tak:

	ab -n 100000 -c 100 -t 1 -k "http://127.0.0.1:8080/100.html"

* n ........ liczba żądań HTTP
* c ........ liczba współbieżnych połączeń
* k ........ włącz opcję *HTTP keep-alives*
* t ......... czas trwania połączeń (w sekundach)

Narzędzie AB jest godne uwagi i proste w użyciu. Posiada dużą wadę w postaci dużego zużycia zasobów oraz brak możliwości skorzystania z architektur SMP lub CMP, które korzystają z wielowątkowych zarządców. Dzieje się tak, ponieważ AB (jak wiele innych, m.in. Siege) używają tylko jednego wątka i przestarzałego trybu polling. AB został napisany kiedy jeszcze przed erą procesorów wielordzeniowych (przed 2001). Co sprawia, że wyniki są kompletnie nieprzydatne.

Podczas testowania gotowych narzędzi napotkałem na dwa główne problemy.

1. aplikacje testujące przerywały działanie z bliżej nieokreślonego powodu. Wyjątki były słabo opisane.
2. jednowątkowe aplikacje nie są w stanie dać rzetelnych wyników testów


### Skrypty testujące wydajność

Gotowe narzędzia opisane powyżej nie dały satysfakcjonujących wyników. Wobec czego postanowiliśmy napisać skrypty do testowania baz danych:

1. jeden skrypt tworzy serie wątków, które nawiązują połączenie z bazą w celu pobrania losowej piosenki. Symulujemy w ten sposób połączenie użytkownika. Obliczane są czasy wykonania pełnej operacji stworzenia oraz zakończenia działania wątków. W ten sposób widzimy jak baza danych reaguje na różne obciążenia (od 1 do 512 połączeń);
2. drugi skrypt liczy średnie czasy dostępu poszczególnych wątków, analizując logi z aplikacji testowej.

### Wyniki testów

#### Wyłączanie i włączanie węzłów bazy Riak

 Przetestowaliśmy zachowanie bazy w przypadku wyłączenia oraz jego dołączenia do klastra. Okazało się, że baza wogóle nie zareagowała na problemy z węzłem. W takim przypadku użytkownicy nie odczują żadnych problemów, co daje nam czas na spokojne naprawienie usterki.

#### Pomiary czasów dostępu dla różnych baz

**MySQL**

![Analiza Mysql1](images/mysql1.png)

![Analiza Mysql2](images/mysql2.png)


Aplikacja bardzo dobrze daje sobie radę z przetwarzaniem do 64 wątków. 128 wątków jest przetwarzane w dobrym czasie, chociaż widać niewielką niestabilność w 2 iteracjach. W przypadku 256 wątków baza jest bardzo stabilna, ale czas ok. 5s jest duzym skokiem. Baza wykazuje dużą niestabilność na poziomie 512 wątków. 30% wahania czasów pokazują, że baza ma problem.

**MongoDB**

![Analiza MongoDB](images/mongodb.png)

Baza wykazuje dużą stabliność do 128 wątków. W przypadku 256 wątków widzimy dużą niestabilność i wahania czasów. Test dla 512 wątków kończył się niepowodzeniem. Dla 64 wątków MongoDB czas jest o 2 wielkości większy niż w bazie MySQL.

**Riak**

![Analiza Riak](images/riak.png)

Baza Riak zarówno jest mniej stabilna niż MySQL i MongoDB, jak również czasu dostępu są o wiele większe. Ponadto test dla 128 wątków zakończył się przerwaniem działania aplikacji.

**Podsumowanie**

![Porównanie](images/podsumowanie.png)

Jak widać na przedstawionym wykresie wydajność 128 wątków MySQL jest taka sama jak 1 wątku MongoDB. Niektóre iteracje bazy Riak charakteryzują się ogromną niestabilnością w porównaniu do dwóch pozostałych baz.
