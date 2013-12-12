## Aplikacja testująca bazy danych

### Założenia ogólne
Stworzony przez nas benchmark składa się z aplikacji napisanej w Ruby On Rails, posiadającej interfejs pozwalający przeglądać, odsłuchiwać oraz pobierać pliki audio.
Aplikacja zbudowana została w standardzie REST, posiada ona 3 zasoby reprezentujące pliki audio, każdy odpowiadający odrębnej bazie danych.

### Obsługa plików
Za obsługę wysyłania plików w aplikacji Railsowej odpowiada gem Carrierwave. Jego niezaprzeczalną zaletą jest wsparcie dla dużej ilości metod składowania danych, co pozwoliło na zunifikowanie metody wysyłania plików przez aplikację na serwer.

### Generowanie zawartości
Do stworzenia plików audio wykorzystywanych w testach użyliśmy skryptu, wykonywanego asynchronicznie przez SideKiq. Pozwoliło to na generowanie dowolnie dużego zbioru danych w formacie wav, w zależności od chwilowej potrzeby.
Skrypt polega na generowaniu losowego tekstu o długości ok. 6 zdań a następnie przekazaniu go do syntezatora mowy espeak, zwracającego porządany plik dźwiękowy w formacie wav.

### Frontend
Do stworzenia estetycznego frontendu użyliśmy frameworku Twitter Bootstrap. Dzięki niemu udało się osiągnąć w niedługim czasie zadowalający efekt wizualny.
