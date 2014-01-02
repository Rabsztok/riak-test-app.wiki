## Architektura serwera

Do naszych testów wykorzystaliśmy dedykowany serwer developerski 8merch.com, aby otrzymać rezultaty najbardziej zgodne z rzeczywistością oraz platformą docelową.

### Specyfikacja sprzętowa

ToDo

### Architektura

Na potrzeby projektu wydzieliliśmy na serwerze 3 kontenery LXC oparte o system Debian Wheeze. Każdy kontener zapisany został na własnym systemie plików o formacie ext4 o rozmiarze 500GB.

Wydzieliliśmy następujące kontenery:

  * application - kontener zawierający aplikację ruby on rails, bazę MySQL oraz pliki audio powiązane z bazą MySQL
  * riak - kontener zawierający klaster bazy danych Riak
  * mongodb - kontener zawierający bazę danych MongoDB

Wirtualizacja użyta w przypadku baz danych Riak oraz MongoDB ma charakter tymczasowy. W wypadku zaakceptowania jednej z wymienionych opcji, planujemy wdrożenie jej korzystając z osobnego serwera dedykowanego specjalnie do przechowywania plików.

Dodatkowym walorem tego rozwiązania jest brak ingerencji w system operacyjny serwera oraz przejrzystość architektury.

 
