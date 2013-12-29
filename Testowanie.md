## Testowanie

### Problemy

Problemy jakie mamy w 8merch, to składowanie plików na dysku, a zatem brak jakichkolwiek mechanizmów bezpieczeństwa przeciw utratom plików oraz sekwencyjny sposób dostępu do plików audio składowanych na dysku.
W naszej pracy zostaną przetestowane różne konfiguracje baz pozwalające rozwiązać powyższe problemy - przechowywanie plików na dysku oraz sekwencyjny dostęp do plików. Testy zostaną przeprowadzone na trzech bazach - relacyjnej MySQL, nierelacyjnej Mongodb oraz rozproszonej Riak. Przetestujemy sytuację gdy informacje o plikach znajdują się w bazie, a pliki na dysku oraz informacje i pliki w bazie.

### 2 podejścia

Pierwsze, gdy baza danych ulega awarii. W przypadku relacyjnej bazy danych MySQL oraz nierelacyjnej Mongodb w momecie awarii nie ma dostępu do bazy. Baza danych Riak nie powinna w żaden sposób ucierpieć na awarii, ze względu na swój rozproszony charakter. Dostęp do danych może w niewielkim stopniu zostać zaburzony, ale po krótkim okresie czasu powinien wrócić do wartości sprzed anomalii, co przetestujemy. Awaria zostanie zasymulowana przez wyłączanie węzła w bazie Riak. Dodamy też węzły do bazy Riak i sprawdzimy czy skalowanie jest liniowe, zgodnie z założeniami teoretycznymi bazy.

Drugie podejście gdy baza działa prawidłowo. Stworzymy środowisko, w którym mamy 95% metod typu ‘GET’ odczytujących piosenki i 5% metod ‘POST’ zapisujących piosenki do bazy, a także bardziej zrównoważone obciążenie 70% zapytań ‘GET’ i 30% zapytań ‘POST’. Wszystkie zapytania będą tworzone wielowątkowo na hoście, na którym znajduje się baza. Następnie kolejkowane i przetwarzanie w tle przez Sidekiq.

### Środowisko

Utworzenie środowiska testującego na hoście z bazami, pozwoli nam wyeliminować czynniki zaburzające pomiary - prędkość łącza internetowego do hosta, narzut związany z dostępem do systemu plików oraz czas dostępu do interfejsu sieciowego.

### Dane wynikowe

Dane jakie interesują nas to: czas dostępu oraz ilość requestów, które obsłuży baza danych. Zwizualizujemy dane na wykresach trójwymiarowych. Obliczona funkcja czasu dostępu będzie zależna od czasu symulacji i ilości zapytań.

### Wnioski

Spodziewamy się, że do pewnego poziomu requestów MySQL oraz Mongodb będą w stanie obsłużyć większą ilość zapytań niż Riak. Natomiast od pewnego progu będzie widać problemy z przetwarzaniem zapytań w bazie MySQL i Mongodb, a tym samym uzasadnione stosowanie bazy Riak.
