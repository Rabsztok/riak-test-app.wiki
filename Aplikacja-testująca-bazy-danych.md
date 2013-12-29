### Założenia ogólne
Stworzony przez nas benchmark składa się z aplikacji napisanej w Ruby On Rails, posiadającej interfejs pozwalający przeglądać, odsłuchiwać oraz pobierać pliki audio.
Aplikacja zbudowana została w standardzie REST, posiada ona 3 zasoby reprezentujące pliki audio, każdy odpowiadający odrębnej bazie danych.

### Backend

#### Obsługa plików
Za obsługę wysyłania plików w aplikacji odpowiada gem Carrierwave. Jego niezaprzeczalną zaletą jest wsparcie dla dużej ilości metod składowania danych, co pozwoliło na zunifikowanie metody wysyłania plików przez aplikację na serwer.
Każdy typ bazy danych ma utworzony własny uploader, dzięki czemu istnieje możliwość korzystania w pełni z poszczególnych zalet testowanych baz danych, jednocześnie udostępniając publicznie jednolite metody dostępu do danych.

#### Architektura
Dzięki temu rozwiązaniu możliwym stała się obsługa wszystkich trzech modelów danych za pomocą jednego kontrolera. Rozwiązanie to wynika z założeń DRY - zasoby które odzwierciedlają ten sam typ danych zostały ujednolicone wprowadzając nowy poziom abstrakcji. Doskonale widać to gdy rozpiszemy architekturę aplikacji:

  * Modele
    * MysqlAudio
    * RiakAudio
    * MongodbAudio

  * Kontrolery
    * AudiosController
  
  * Akcje
    * index
    * download
    * new
    * destroy

Wszystkie modele zawarte w aplikacji korzystają z wspólnego modułu o nazwie Audio.
Rozszerza on je o możliwość generowania plików audio oraz zawiera akcesory do nazwy i url pliku muzycznego.
Dzięki temu rozwiązaniu już na początku tworzenia aplikacji ograniczyliśmy zbędny rozrost modeli, który prowadziłby do zmniejszenia czytelności kodu.

#### Generowanie zawartości
Do stworzenia plików audio wykorzystywanych w testach użyliśmy skryptu, wykonywanego asynchronicznie przez SideKiq. Pozwoliło to na generowanie dowolnie dużego zbioru danych w formacie wav, w zależności od chwilowej potrzeby.
Skrypt polega na generowaniu losowego tekstu o długości 6 zdań a następnie wywołania polecenia w powłoce UNIX

      $ echo "#{lyrics}" | espeak --stdin -s 120 --stdout > #{file.path}

Polecenie to przekazuje wygenerowany tekst do syntezatora mowy espeak, opcja -s odwołuje się do prędkości z jaką wyczytywany jest tekst przez lektora --stdout powoduje przekierowanie wyjścia z programu do powłoki systemu. Polecenie jest tworzone w oparciu o dwie zmienne aplikacji:

  * **lyrics** oznacza wygenerowany wcześniej tekst utworu.
  * **file.path** ścieżkę do tymczasowego pliku audio w którym zostanie zapisany utwór.

W rezultacie wykonania skryptu otrzymujemy utworzony obiekt jednego z modeli testowej aplikacji wraz z załączonym do niego plikiem audio w formacie wav.

#### Zadania w tle

Do wykonywania obciążających zadań takich jak testowanie aplikacji, czy generowanie plików audio użyliśmy gema Sidekiq. Korzystając z bazy danych Redis oraz wykonując zadania współbeżnie pozwala na kilkukrotne zwiększenie tempa zapełniania bazy danych. 

### Frontend

#### Użyte technologie

Do utworzenia pierwszej wersji aplikacji zastosowaliśmy wygenerowane pliki scaffold, korzystając z wbudowanych generatorów Ruby on Rails oraz gemu "twitter-bootstrap-rails". Niewielkim nakładem pracy otrzymaliśmy funkcjonalny frontend zgodny z wzorcem architektury REST. Po ukończeniu prac związanych z generowaniem plików audio oraz obsługą wszystkich testowanych baz danych, uporządkowaliśmy widoki pozostawiając jedynie paginowany widok listy plików. Odpowiadający dzięki odpowiedniemu routingowi na jednoczesną obsługę wszystkich trzech zasobów aplikacji bez znaczących modyfikacji.

#### Framework
Do stworzenia estetycznego frontendu użyliśmy frameworku Twitter Bootstrap. Co pozwoliło osiągnąć w niedługim czasie zadowalający efekt wizualny.

![indeks](https://s3.amazonaws.com/diigo/7628445_193404965_12358523?AWSAccessKeyId=0R7FMW7AXRVCYMAPTPR2&Expires=1388326162&Signature=f9ECprIAqAmWATh7ZJ04cfrtEwU%3D)
