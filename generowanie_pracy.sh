#!/bin/bash
pandoc --chapters -s -t latex rozdziały/0.Wstęp.md rozdziały/1.Organizacja-pracy.md rozdziały/2.Geneza-problemu.md rozdziały/3.Podstawy-teoretyczne.md rozdziały/4.Architektura.md rozdziały/5.Aplikacja-testująca-bazy-danych.md rozdziały/6.Testowanie.md rozdziały/7.Instalacja-i-konfiguracja.md rozdziały/8.Podsumowanie-i-wnioski.md rozdziały/9.Bibliografia.md -o praca_inzynierska2.tex --template=praca_inzynierska_template.tex
pdflatex praca_inzynierska2.tex
