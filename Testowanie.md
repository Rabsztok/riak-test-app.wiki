## Testowanie

### Problem

Aktualnie wszystkie utwory muzyczne przechowywane są dysku w postaci plików audio. Generuje to następujące problemy

* problem z zarządzaniem plikami,
* możliwość łatwej utraty danych.

Problem z zarządzaniem plikami spowodowany jest potrzebą utrzymania stałego i zapamiętanego miejsca składowania plików. Nie jest możliwe łatwe przenoszenie plików wraz ze zmianami w kodzie aplikacji. W przypadku gdy miejsce na kontenerze do przechowywania danych się skończy, potrzebna jest skomplikowana operacja migracji danych na nowy kontener, co wiąże się z dużą ilością pracy.
 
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
* narzut związany z dostępem do systemu plików, w którym przechowywane byłe pliki wg. starego modelu,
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
